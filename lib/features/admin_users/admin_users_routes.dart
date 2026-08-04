import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_exception.dart';
import '../../core/router/route_names.dart';
import '../../core/widgets/widgets.dart';
import 'admin_user_detail_screen.dart';
import 'admin_user_form_screen.dart';
import 'admin_user_list_screen.dart';
import 'admin_user_repository.dart';

/// Routes for the admin-only Users section.
///
///  - `/admin/users`           -> AdminUserListScreen
///  - `/admin/users/new`       -> AdminUserFormScreen (create)
///  - `/admin/users/:id`       -> AdminUserDetailScreen
///  - `/admin/users/:id/edit`  -> AdminUserFormScreen (edit, preloads the user)
final List<RouteBase> adminUsersRoutes = [
  GoRoute(
    path: Routes.adminUsers,
    builder: (context, state) => const AdminUserListScreen(),
  ),
  GoRoute(
    path: '/admin/users/new',
    builder: (context, state) => const AdminUserFormScreen(),
  ),
  GoRoute(
    path: Routes.adminUserDetail,
    builder: (context, state) {
      final id = int.parse(state.pathParameters['id']!);
      return AdminUserDetailScreen(userId: id);
    },
  ),
  GoRoute(
    path: '/admin/users/:id/edit',
    builder: (context, state) {
      final id = int.parse(state.pathParameters['id']!);
      return Consumer(
        builder: (context, ref, _) {
          final userAsync = ref.watch(adminUserDetailProvider(id));
          return userAsync.when(
            data: (user) => AdminUserFormScreen(existing: user),
            loading: () => const Scaffold(body: LoadingState()),
            error: (error, stack) => Scaffold(
              appBar: AppBar(title: const Text('Edit user')),
              body: ErrorState(
                message: error is ApiException ? error.message : 'Failed to load user.',
                onRetry: () => ref.invalidate(adminUserDetailProvider(id)),
              ),
            ),
          );
        },
      );
    },
  ),
];
