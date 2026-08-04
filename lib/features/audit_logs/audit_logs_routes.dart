import 'package:go_router/go_router.dart';

import '../../core/router/route_names.dart';
import 'audit_log_detail_screen.dart';
import 'audit_log_list_screen.dart';

/// Routes for the admin-only Audit Logs section.
///
///  - `/admin/audit-logs`      -> AuditLogListScreen
///  - `/admin/audit-logs/:id`  -> AuditLogDetailScreen
final List<RouteBase> auditLogsRoutes = [
  GoRoute(
    path: Routes.adminAuditLogs,
    builder: (context, state) => const AuditLogListScreen(),
  ),
  GoRoute(
    path: '${Routes.adminAuditLogs}/:id',
    builder: (context, state) {
      final id = int.parse(state.pathParameters['id']!);
      return AuditLogDetailScreen(logId: id);
    },
  ),
];
