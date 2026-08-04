import 'package:go_router/go_router.dart';

import '../../core/router/route_names.dart';
import 'label_detail_screen.dart';
import 'label_form_screen.dart';
import 'label_list_screen.dart';

/// Routes owned by the Labels module. `labelCreate` is registered before
/// `labelDetail` so the literal `/labels/new` path wins over the `:id`
/// wildcard when spliced into the app router.
final List<RouteBase> labelsRoutes = [
  GoRoute(path: Routes.labels, builder: (context, state) => const LabelListScreen()),
  GoRoute(path: Routes.labelCreate, builder: (context, state) => const LabelFormScreen()),
  GoRoute(
    path: Routes.labelDetail,
    builder: (context, state) => LabelDetailScreen(labelId: state.pathParameters['id']!),
  ),
];
