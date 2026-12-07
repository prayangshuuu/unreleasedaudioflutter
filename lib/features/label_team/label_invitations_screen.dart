import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import 'label_invitation_repository.dart';
import 'label_team_models.dart';

/// Pending/past invitations for a single label
/// (`/labels/:id/invitations`, `labelId` = the label's `public_id`).
class LabelInvitationsScreen extends ConsumerStatefulWidget {
  final String labelId;

  const LabelInvitationsScreen({super.key, required this.labelId});

  @override
  ConsumerState<LabelInvitationsScreen> createState() => _LabelInvitationsScreenState();
}

class _LabelInvitationsScreenState extends ConsumerState<LabelInvitationsScreen> {
  final _listKey = GlobalKey<PaginatedListViewState<LabelInvitation>>();
  bool _busy = false;

  Future<void> _invite() async {
    final emailController = TextEditingController();
    String role = kLabelRoles.first;
    final permissions = <String, bool>{for (final k in kLabelPermissionKeys) k: false};

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Invite by email'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                SizedBox(height: context.ua.spaceMd),
                DropdownButtonFormField<String>(
                  initialValue: role,
                  decoration: const InputDecoration(labelText: 'Role'),
                  items: kLabelRoles.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                  onChanged: (v) => setDialogState(() => role = v ?? role),
                ),
                SizedBox(height: context.ua.spaceSm),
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
            UAButton.primary(label: 'Send invite', expand: false, onPressed: () => Navigator.pop(context, true)),
          ],
        ),
      ),
    );

    if (result != true || emailController.text.trim().isEmpty || !mounted) return;

    setState(() => _busy = true);
    try {
      await ref.read(labelInvitationRepositoryProvider).invite(
            widget.labelId,
            email: emailController.text.trim(),
            role: role,
            permissions: permissions,
          );
      if (mounted) showAppSnackBar(context, 'Invitation sent.');
      _listKey.currentState?.refresh();
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend(LabelInvitation invitation) async {
    setState(() => _busy = true);
    try {
      await ref.read(labelInvitationRepositoryProvider).resend(invitation.id);
      if (mounted) showAppSnackBar(context, 'Invitation resent.');
      _listKey.currentState?.refresh();
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _revoke(LabelInvitation invitation) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Revoke invitation',
      message: 'Revoke the invitation sent to ${invitation.email}?',
      confirmLabel: 'Revoke',
    );
    if (!confirmed || !mounted) return;

    setState(() => _busy = true);
    try {
      await ref.read(labelInvitationRepositoryProvider).revoke(invitation.id);
      if (mounted) showAppSnackBar(context, 'Invitation revoked.');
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
      appBar: AppBar(title: const Text('Invitations')),
      body: AbsorbPointer(
        absorbing: _busy,
        child: PaginatedListView<LabelInvitation>(
          key: _listKey,
          fetchPage: (page) => ref.read(labelInvitationRepositoryProvider).list(widget.labelId, page: page),
          emptyIcon: LucideIcons.mail,
          emptyTitle: 'No invitations yet.',
          itemBuilder: (context, invitation) => Card(
            child: ListTile(
              leading: const Icon(LucideIcons.mail, size: UAIconSize.md),
              title: Text(invitation.email, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(
                'Role: ${invitation.role} · Expires ${AppFormatters.date(invitation.expiresAt?.toIso8601String())}',
              ),
              trailing: invitation.status == 'pending'
                  ? PopupMenuButton<String>(
                      onSelected: (action) {
                        if (action == 'resend') _resend(invitation);
                        if (action == 'revoke') _revoke(invitation);
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(value: 'resend', child: Text('Resend')),
                        PopupMenuItem(value: 'revoke', child: Text('Revoke')),
                      ],
                      child: StatusBadge(status: invitation.expired ? 'expired' : invitation.status),
                    )
                  : StatusBadge(status: invitation.expired ? 'expired' : invitation.status),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _invite,
        icon: const Icon(LucideIcons.userPlus, size: UAIconSize.md),
        label: const Text('Invite'),
      ),
    );
  }
}
