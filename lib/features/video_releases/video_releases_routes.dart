import 'package:go_router/go_router.dart';

import '../../core/router/route_names.dart';
import 'video_release_detail_screen.dart';
import 'video_release_form_screen.dart';
import 'video_release_list_screen.dart';

/// Routes owned by the Video Releases module. The admin-create path
/// (`/video-releases/new`) has no constant in [Routes] yet — it's a literal
/// string here, registered before `videoReleaseDetail` so it wins over the
/// `:id` wildcard when spliced into the app router.
final List<RouteBase> videoReleasesRoutes = [
  GoRoute(path: Routes.videoReleases, builder: (context, state) => const VideoReleaseListScreen()),
  GoRoute(path: '/video-releases/new', builder: (context, state) => const VideoReleaseFormScreen()),
  GoRoute(
    path: Routes.videoReleaseDetail,
    builder: (context, state) => VideoReleaseDetailScreen(releaseId: state.pathParameters['id']!),
  ),
];
