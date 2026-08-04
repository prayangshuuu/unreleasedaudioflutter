import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../core/widgets/widgets.dart';
import 'label_team_models.dart';
import 'label_team_repository.dart';

/// Bottom sheet for CRUD on a label's reusable permission templates
/// (`/labels/{label}/permission-templates`). Opened from [LabelTeamScreen]'s
/// app bar and from the invite-by-email flow in [LabelInvitationsScreen].
Future<void> showLabelPermissionTemplatesSheet(BuildContext context, WidgetRef ref, String labelId) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _TemplatesSheet(labelId: labelId),
  );
}

class _TemplatesSheet extends ConsumerStatefulWidget {
  final String labelId;

  const _TemplatesSheet({required this.labelId});

  @override
  ConsumerState<_TemplatesSheet> createState() => _TemplatesSheetState();
}

class _TemplatesSheetState extends ConsumerState<_TemplatesSheet> {
  late Future<List<PermissionTemplate>> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = ref.read(labelTeamRepositoryProvider).listTemplates(widget.labelId);
  }

  Future<void> _editTemplate({PermissionTemplate? existing}) async {
    final nameController = TextEditingController(text: existing?.name ?? '');
    final permissions = <String, bool>{
      for (final k in kLabelPermissionKeys) k: existing?.permissions[k] ?? false,
    };

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'New template' : 'Edit template'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Name')),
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

    if (saved != true || nameController.text.trim().isEmpty || !mounted) return;

    try {
      if (existing == null) {
        await ref.read(labelTeamRepositoryProvider).createTemplate(
              widget.labelId,
              name: nameController.text.trim(),
              permissions: permissions,
            );
      } else {
        await ref.read(labelTeamRepositoryProvider).updateTemplate(
              widget.labelId,
              existing.id,
              name: nameController.text.trim(),
              permissions: permissions,
            );
      }
      if (mounted) setState(_load);
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  Future<void> _deleteTemplate(PermissionTemplate template) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Delete template',
      message: 'Delete "${template.name}"?',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;

    try {
      await ref.read(labelTeamRepositoryProvider).deleteTemplate(widget.labelId, template.id);
      if (mounted) setState(_load);
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Permission templates', style: Theme.of(context).textTheme.titleMedium),
                IconButton(icon: const Icon(Icons.add_rounded), onPressed: () => _editTemplate()),
              ],
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 400),
              child: FutureBuilder<List<PermissionTemplate>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Padding(padding: EdgeInsets.all(24), child: LoadingState());
                  }
                  if (snapshot.hasError) {
                    return ErrorState(message: 'Failed to load templates.', onRetry: () => setState(_load));
                  }
                  final templates = snapshot.data ?? const [];
                  if (templates.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(24),
                      child: EmptyState(icon: Icons.rule_folder_outlined, title: 'No templates yet'),
                    );
                  }
                  return ListView.builder(
                    shrinkWrap: true,
                    itemCount: templates.length,
                    itemBuilder: (context, i) {
                      final t = templates[i];
                      return ListTile(
                        title: Text(t.name),
                        subtitle: Text(t.permissions.entries.where((e) => e.value).map((e) => e.key).join(', ')),
                        onTap: () => _editTemplate(existing: t),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline_rounded),
                          onPressed: () => _deleteTemplate(t),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
