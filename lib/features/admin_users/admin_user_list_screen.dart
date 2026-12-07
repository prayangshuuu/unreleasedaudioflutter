import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/router/route_names.dart';
import '../../core/theme/ua_spacing.dart';
import '../../core/widgets/widgets.dart';
import 'admin_user_models.dart';
import 'admin_user_repository.dart';

class AdminUserListScreen extends ConsumerStatefulWidget {
  const AdminUserListScreen({super.key});

  @override
  ConsumerState<AdminUserListScreen> createState() => _AdminUserListScreenState();
}

class _AdminUserListScreenState extends ConsumerState<AdminUserListScreen> {
  final _listKey = GlobalKey<PaginatedListViewState<AdminUser>>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Users')),
      body: PaginatedListView<AdminUser>(
        key: _listKey,
        fetchPage: (page) => ref.read(adminUserRepositoryProvider).list(page: page),
        emptyIcon: LucideIcons.users,
        emptyTitle: 'No users yet',
        itemBuilder: (context, user) => UACard(
          onTap: () async {
            await context.push('${Routes.adminUsers}/${user.id}');
            _listKey.currentState?.refresh();
          },
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: UAPhoto(
              semanticLabel: user.name,
              networkUrl: user.profilePhotoUrl,
              width: UAIconSize.xl,
              height: UAIconSize.xl,
              radius: UARadius.pill,
              grain: false,
              fallbackIcon: LucideIcons.user,
            ),
            title: Text(user.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(user.email, maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: StatusBadge(status: user.primaryRole),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await context.push('${Routes.adminUsers}/new');
          _listKey.currentState?.refresh();
        },
        icon: const Icon(LucideIcons.plus),
        label: const Text('New user'),
      ),
    );
  }
}
