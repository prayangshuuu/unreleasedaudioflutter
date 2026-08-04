import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_exception.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import 'admin_user_models.dart';
import 'admin_user_repository.dart';

class AdminUserDetailScreen extends ConsumerStatefulWidget {
  final int userId;

  const AdminUserDetailScreen({super.key, required this.userId});

  @override
  ConsumerState<AdminUserDetailScreen> createState() => _AdminUserDetailScreenState();
}

class _AdminUserDetailScreenState extends ConsumerState<AdminUserDetailScreen> {
  bool _busy = false;

  Future<void> _delete(AdminUser user) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Delete user',
      message: 'Permanently delete ${user.name}? This cannot be undone.',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;

    setState(() => _busy = true);
    try {
      await ref.read(adminUserRepositoryProvider).delete(user.id);
      if (mounted) {
        showAppSnackBar(context, 'User deleted.');
        context.pop();
      }
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(adminUserDetailProvider(widget.userId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('User'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () async {
              await context.push('/admin/users/${widget.userId}/edit');
              ref.invalidate(adminUserDetailProvider(widget.userId));
            },
          ),
        ],
      ),
      body: AbsorbPointer(
        absorbing: _busy,
        child: AsyncValueView(
          value: userAsync,
          onRetry: () => ref.invalidate(adminUserDetailProvider(widget.userId)),
          data: (user) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundImage: user.profilePhotoUrl != null ? NetworkImage(user.profilePhotoUrl!) : null,
                      child: user.profilePhotoUrl == null
                          ? Text(user.name.isNotEmpty ? user.name[0].toUpperCase() : '?', style: const TextStyle(fontSize: 28))
                          : null,
                    ),
                    const SizedBox(height: 8),
                    Text(user.name, style: Theme.of(context).textTheme.titleLarge),
                    Text(user.email, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SectionCard(
                title: 'Account',
                child: Column(
                  children: [
                    LabeledValue(
                      label: 'Roles',
                      valueWidget: user.roles.isEmpty
                          ? const Text('—', textAlign: TextAlign.right)
                          : Wrap(
                              alignment: WrapAlignment.end,
                              spacing: 6,
                              children: user.roles.map((r) => StatusBadge(status: r)).toList(),
                            ),
                    ),
                    LabeledValue(label: 'Client #', value: user.clientNumber ?? '—'),
                    LabeledValue(
                      label: 'Email verified',
                      valueWidget: Icon(
                        user.emailVerified ? Icons.check_circle_rounded : Icons.cancel_outlined,
                        color: user.emailVerified ? Colors.green : Theme.of(context).colorScheme.outline,
                        size: 20,
                      ),
                    ),
                    LabeledValue(label: 'Joined', value: AppFormatters.date(user.createdAt?.toIso8601String())),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SectionCard(
                title: 'Labels',
                child: user.labels.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text('Not a member of any label.'),
                      )
                    : Column(
                        children: user.labels
                            .map((l) => ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(l.name),
                                  subtitle: Text([if (l.role != null) l.role!, if (l.status != null) l.status!].join(' · ')),
                                ))
                            .toList(),
                      ),
              ),
              const SizedBox(height: 24),
              AppButton(
                label: 'Delete user',
                icon: Icons.delete_outline_rounded,
                color: Theme.of(context).colorScheme.error,
                onPressed: _busy ? null : () => _delete(user),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
