import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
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
    final tokens = context.ua;

    return Scaffold(
      appBar: AppBar(
        title: const Text('User'),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.pencil),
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
            padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
            children: [
              Center(
                child: Column(
                  children: [
                    UAPhoto(
                      semanticLabel: user.name,
                      networkUrl: user.profilePhotoUrl,
                      width: tokens.spaceXxxl,
                      height: tokens.spaceXxxl,
                      radius: UARadius.pill,
                      grain: false,
                      fallbackIcon: LucideIcons.user,
                    ),
                    SizedBox(height: tokens.spaceSm),
                    Text(user.name, style: Theme.of(context).textTheme.headlineSmall),
                    Text(user.email, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
              SizedBox(height: tokens.spaceLg),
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
                              spacing: tokens.spaceXs,
                              children: user.roles.map((r) => StatusBadge(status: r)).toList(),
                            ),
                    ),
                    LabeledValue(label: 'Client #', value: user.clientNumber ?? '—'),
                    LabeledValue(
                      label: 'Email verified',
                      valueWidget: Icon(
                        user.emailVerified ? LucideIcons.circleCheck : LucideIcons.circleX,
                        color: user.emailVerified ? tokens.ink : tokens.mutedInk,
                        size: UAIconSize.sm,
                      ),
                    ),
                    LabeledValue(label: 'Joined', value: AppFormatters.date(user.createdAt?.toIso8601String())),
                  ],
                ),
              ),
              SizedBox(height: tokens.spaceBase),
              SectionCard(
                title: 'Labels',
                child: user.labels.isEmpty
                    ? Padding(
                        padding: EdgeInsets.symmetric(vertical: tokens.spaceSm),
                        child: const Text('Not a member of any label.'),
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
              SizedBox(height: tokens.spaceLg),
              UAButton.secondary(
                label: 'Delete user',
                icon: LucideIcons.trash2,
                onPressed: _busy ? null : () => _delete(user),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
