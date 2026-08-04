import 'package:go_router/go_router.dart';

import '../../core/router/route_names.dart';
import 'downloads_screen.dart';

final List<RouteBase> downloadsRoutes = [
  GoRoute(path: Routes.downloads, builder: (context, state) => const DownloadsScreen()),
];
