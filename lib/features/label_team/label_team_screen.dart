import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../core/widgets/widgets.dart';
import 'label_permission_templates_sheet.dart';
import 'label_team_models.dart';
import 'label_team_repository.dart';

/// Team roster for a single label, nested under that label's detail flow
/// (`/labels/:id/team`, `labelId` = the label's `public_id`).
class LabelTeamScreen extends ConsumerStatefulWidget {
  final String labelId;

  const LabelTeamScreen({super.key, required this.labelId});

  @override
  ConsumerState<LabelTeamScreen> createState() => _LabelTeamScreenState();
}

class _LabelTeamScreenState extends ConsumerState<LabelTeamScreen> {
  final _listKey = GlobalKey<PaginatedListViewState<LabelMember>>();
  bool _busy = false;

  Future<void> _addMember() async {
    final emailController = TextEditingController();
    String role = kLabelRoles.first;
    final permissions = <String, bool>{for (final k in kLabelPermissionKeys) k: false};

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add team member'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    helperText: 'Must be an existing user — otherwise use Invitations.',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: role,
                  decoration: const InputDecoration(labelText: 'Role'),
                  items: kLabelRoles.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                  onChanged: (v) => setDialogState(() => role = v ?? role),
                ),
                const SizedBox(height: 8),
                Text('Permissions', style: Theme.of(context).textTheme.labelLarge),
                ...kLabelPermissionKeys.map((k) => CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: Text(k),
                      value: permissions[k],
                      onChanged: (v) => setDialogState(() => permissions[k] = v ?? false),
                    )),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Add')),
          ],
        ),
      ),
    );

    if (result != true || emailController.text.trim().isEmpty || !mounted) return;

    setState(() => _busy = true);
    try {
      await ref.read(labelTeamRepositoryProvider).attachMember(
            widget.labelId,
            email: emailController.text.trim(),
            role: role,
            permissions: permissions,
          );
      if (mounted) showAppSnackBar(context, 'Member added.');
      _listKey.currentState?.refresh();
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _editMember(LabelMember member) async {
    String role = member.role ?? kLabelRoles.first;
    String status = member.status ?? kLabelMemberStatuses.first;
    final permissions = <String, bool>{for (final k in kLabelPermissionKeys) k: member.permissions[k] ?? false};

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(member.userName),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(member.userEmail, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: role,
                  decoration: const InputDecoration(labelText: 'Role'),
                  items: kLabelRoles.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                  onChanged: (v) => setDialogState(() => role = v ?? role),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: kLabelMemberStatuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                  onChanged: (v) => setDialogState(() => status = v ?? status),
                ),
                const SizedBox(height: 8),
                Text('Permissions', style: Theme.of(context).textTheme.labelLarge),
                ...kLabelPermissionKeys.map((k) => CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: Text(k),
                      value: permissions[k],
                      onChanged: (v) => setDialogState(() => permissions[k] = v ?? false),
                    )),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save')),
          ],
        ),
      ),
    );

    if (result != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await ref.read(labelTeamRepositoryProvider).updateMember(
            widget.labelId,
            member.userId,
            role: role,
            status: status,
            permissions: permissions,
          );
      if (mounted) showAppSnackBar(context, 'Membership updated.');
      _listKey.currentState?.refresh();
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _removeMember(LabelMember member) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Remove member',
      message: 'Remove ${member.userName} from this label?',
      confirmLabel: 'Remove',
    );
    if (!confirmed || !mounted) return;

    setState(() => _busy = true);
    try {
      await ref.read(labelTeamRepositoryProvider).removeMember(widget.labelId, member.userId);
      if (mounted) showAppSnackBar(context, 'Member removed.');
      _listKey.currentState?.refresh();
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Team'),
        actions: [
          IconButton(
            icon: const Icon(Icons.rule_folder_outlined),
            tooltip: 'Permission templates',
            onPressed: () => showLabelPermissionTemplatesSheet(context, ref, widget.labelId),
          ),
        ],
      ),
      body: AbsorbPointer(
        absorbing: _busy,
        child: PaginatedListView<LabelMember>(
          key: _listKey,
          fetchPage: (page) => ref.read(labelTeamRepositoryProvider).listMembers(widget.labelId, page: page),
          emptyIcon: Icons.groups_outlined,
          emptyTitle: 'No team members yet',
          itemBuilder: (context, member) => Card(
            child: ListTile(
              leading: CircleAvatar(child: Text(member.userName.isNotEmpty ? member.userName[0].toUpperCase() : '?')),
              title: Text(member.userName, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(member.userEmail, maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (member.role != null) StatusBadge(status: member.role!),
                  IconButton(
                    icon: const Icon(Icons.person_remove_outlined),
                    onPressed: () => _removeMember(member),
                  ),
                ],
              ),
              onTap: () => _editMember(member),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addMember,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add member'),
      ),
    );
  }
}
