import 'package:go_router/go_router.dart';

import '../../core/router/route_names.dart';
import 'api_tokens_screen.dart';

/// Routes for the self-service API Tokens section (any authenticated user).
///
///  - `/settings/api-tokens` -> ApiTokensScreen
final List<RouteBase> apiTokensRoutes = [
  GoRoute(
    path: Routes.apiTokens,
    builder: (context, state) => const ApiTokensScreen(),
  ),
];
