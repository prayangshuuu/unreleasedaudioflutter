/// Routes owned by the Releases feature. See the bottom of this file for the
/// full manifest description; splice these into the shared app router
/// (`Routes.releases` belongs inside the bottom-nav `StatefulShellBranch`,
/// the rest are pushed on top like `Routes.profile`).
library;

import 'package:go_router/go_router.dart';

import '../../core/router/route_names.dart';
import 'release_detail_screen.dart';
import 'release_form_screen.dart';
import 'release_list_screen.dart';
import 'release_transfer_screen.dart';

final List<RouteBase> releasesRoutes = [
  GoRoute(
    path: Routes.releases,
    builder: (context, state) => ReleaseListScreen(initialStatus: state.uri.queryParameters['status']),
  ),
  GoRoute(
    path: Routes.releaseCreate,
    builder: (context, state) => const ReleaseFormScreen(),
  ),
  GoRoute(
    path: Routes.releaseTransfer,
    builder: (context, state) => const ReleaseTransferScreen(),
  ),
  GoRoute(
    path: '${Routes.releaseDetail}/edit',
    builder: (context, state) => ReleaseFormScreen(releaseId: state.pathParameters['id']),
  ),
  GoRoute(
    path: Routes.releaseDetail,
    builder: (context, state) => ReleaseDetailScreen(
      releaseId: state.pathParameters['id']!,
      initialTab: state.uri.queryParameters['tab'],
    ),
  ),
];
