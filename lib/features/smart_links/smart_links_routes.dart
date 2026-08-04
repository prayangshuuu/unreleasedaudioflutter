import 'package:go_router/go_router.dart';

import '../../core/router/route_names.dart';
import 'smart_link_detail_screen.dart';
import 'smart_link_form_screen.dart';
import 'smart_link_list_screen.dart';
import 'smart_link_models.dart';

/// Routes for the Smart Links feature. `/smartlinks/new` and
/// `/smartlinks/:id/edit` are local paths (no constants exist for them in
/// [Routes]) — kept here rather than editing the shared route registry,
/// which is out of scope for this feature module. Create/edit screens are
/// admin-only; the screens themselves don't re-guard since the router's
/// admin-only prefix guard only covers `/admin/*` — visibility is instead
/// controlled by only exposing the entry points (FAB, edit button) to admins.
final List<RouteBase> smartLinksRoutes = [
  GoRoute(path: Routes.smartLinks, builder: (context, state) => const SmartLinkListScreen()),
  GoRoute(path: '/smartlinks/new', builder: (context, state) => const SmartLinkFormScreen()),
  GoRoute(
    path: Routes.smartLinkDetail,
    builder: (context, state) => SmartLinkDetailScreen(smartLinkId: int.parse(state.pathParameters['id']!)),
  ),
  GoRoute(
    path: '/smartlinks/:id/edit',
    builder: (context, state) => SmartLinkFormScreen(existing: state.extra as SmartLink?),
  ),
];
