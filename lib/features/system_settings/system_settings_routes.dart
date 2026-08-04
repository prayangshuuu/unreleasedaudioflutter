import 'package:go_router/go_router.dart';

import '../../core/router/route_names.dart';
import 'system_settings_screen.dart';

/// Routes for the admin-only System Settings section.
///
///  - `/admin/settings` -> SystemSettingsScreen
final List<RouteBase> systemSettingsRoutes = [
  GoRoute(
    path: Routes.adminSettings,
    builder: (context, state) => const SystemSettingsScreen(),
  ),
];
