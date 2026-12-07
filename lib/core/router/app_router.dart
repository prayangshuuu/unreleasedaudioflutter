import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin_users/admin_users_routes.dart';
import '../../features/api_tokens/api_tokens_routes.dart';
import '../../features/artists/artists_routes.dart';
import '../../features/audit_logs/audit_logs_routes.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/splash_screen.dart';
import '../../features/auth/two_factor_screen.dart';
import '../../features/catalog/catalog_routes.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/downloads/downloads_routes.dart';
import '../../features/faqs/faqs_routes.dart';
import '../../features/financial/financial_routes.dart';
import '../../features/financial/financial_screen.dart';
import '../../features/label_team/label_team_routes.dart';
import '../../features/labels/labels_routes.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/releases/release_list_screen.dart';
import '../../features/releases/releases_routes.dart';
import '../../features/smart_links/smart_links_routes.dart';
import '../../features/system_settings/system_settings_routes.dart';
import '../../features/tickets/tickets_routes.dart';
import '../../features/tracks/tracks_routes.dart';
import '../../features/video_releases/video_releases_routes.dart';
import '../../features/webhooks/webhooks_routes.dart';
import '../auth/auth_provider.dart';
import '../auth/auth_state.dart';
import '../widgets/brand_gallery_screen.dart';
import 'app_shell.dart';
import 'placeholder_screen.dart';
import 'route_names.dart';

/// Notifies go_router to re-evaluate `redirect` whenever auth state changes
/// (e.g. login succeeds, token expires, logout). Without this, go_router
/// only re-evaluates redirects on navigation, not on external state changes.
class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier(Ref ref) {
    ref.listen<AuthState>(authProvider, (previous, next) => notifyListeners());
  }
}

final goRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _AuthRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final loc = state.matchedLocation;

      if (authState.status == AuthStatus.initial) {
        return loc == Routes.splash ? null : Routes.splash;
      }

      final isAuthRoute = loc == Routes.login || loc == Routes.twoFactor || loc == Routes.splash;

      if (authState.status == AuthStatus.twoFactorRequired) {
        return loc == Routes.twoFactor ? null : Routes.twoFactor;
      }

      if (!authState.isAuthenticated) {
        return isAuthRoute && loc != Routes.splash ? null : Routes.login;
      }

      // Authenticated: bounce away from auth-only routes.
      if (isAuthRoute) return Routes.dashboard;

      // Admin-only section guard.
      if (loc.startsWith('/admin') && authState.user?.isAdmin != true) {
        return Routes.dashboard;
      }

      return null;
    },
    routes: [
      GoRoute(path: Routes.splash, builder: (context, state) => const SplashScreen()),
      GoRoute(path: Routes.login, builder: (context, state) => const LoginScreen()),
      GoRoute(path: Routes.twoFactor, builder: (context, state) => const TwoFactorScreen()),

      // ─── Bottom-nav tabs (StatefulShellRoute branches) ───────────────────
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.dashboard, builder: (context, state) => const DashboardScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.releases,
              builder: (context, state) => ReleaseListScreen(initialStatus: state.uri.queryParameters['status']),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.financial, builder: (context, state) => const FinancialScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.notifications, builder: (context, state) => const NotificationsScreen()),
          ]),
        ],
      ),

      // Pushed on top of the shell (not part of the bottom-nav stacks).
      GoRoute(path: Routes.profile, builder: (context, state) => const ProfileScreen()),
      if (kDebugMode)
        GoRoute(path: Routes.brandGallery, builder: (context, state) => const BrandGalleryScreen()),

      // ─── Feature routes (everything but the 4 shell-tab roots above) ─────
      ...releasesRoutes.where((r) => r is! GoRoute || r.path != Routes.releases),
      ...tracksRoutes,
      ...artistsRoutes,
      ...labelsRoutes,
      ...videoReleasesRoutes,
      ...financialRoutes.where((r) => r is! GoRoute || r.path != Routes.financial),
      ...ticketsRoutes,
      ...faqsRoutes,
      ...downloadsRoutes,
      ...smartLinksRoutes,
      ...catalogRoutes,
      ...adminUsersRoutes,
      ...auditLogsRoutes,
      ...webhooksRoutes,
      ...labelTeamRoutes,
      ...systemSettingsRoutes,
      ...apiTokensRoutes,

      // ─── Placeholders for anything not yet built (e.g. admin FAQ CRUD) ───
      ..._placeholderRoutes,
    ],
  );
});

/// Paths with no real screen yet. Every entry here is a deliberate,
/// documented gap — not an oversight (see REST_API.md for the corresponding
/// backend endpoints, which do exist).
final _placeholderTitles = <String, String>{
  Routes.adminFaqs: 'FAQ Management',
};

final _placeholderRoutes = [
  for (final entry in _placeholderTitles.entries)
    GoRoute(
      path: entry.key,
      builder: (context, state) => PlaceholderScreen(title: entry.value),
    ),
];
