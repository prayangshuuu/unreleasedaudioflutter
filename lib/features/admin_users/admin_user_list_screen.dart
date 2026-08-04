import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/route_names.dart';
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
        emptyIcon: Icons.people_outline_rounded,
        emptyTitle: 'No users yet',
        itemBuilder: (context, user) => Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundImage: user.profilePhotoUrl != null ? NetworkImage(user.profilePhotoUrl!) : null,
              child: user.profilePhotoUrl == null
                  ? Text(user.name.isNotEmpty ? user.name[0].toUpperCase() : '?')
                  : null,
            ),
            title: Text(user.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(user.email, maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: StatusBadge(status: user.primaryRole),
            onTap: () async {
              await context.push('${Routes.adminUsers}/${user.id}');
              _listKey.currentState?.refresh();
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await context.push('${Routes.adminUsers}/new');
          _listKey.currentState?.refresh();
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('New user'),
      ),
    );
  }
}
