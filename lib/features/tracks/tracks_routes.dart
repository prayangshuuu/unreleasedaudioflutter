/// Routes owned by the Tracks (+ Track Licenses) feature. See the bottom of
/// this file for the full manifest description; splice these into the
/// shared app router (`Routes.tracks` belongs inside the bottom-nav
/// `StatefulShellBranch`, the rest are pushed on top like `Routes.profile`).
library;

import 'package:go_router/go_router.dart';

import '../../core/router/route_names.dart';
import 'track_detail_screen.dart';
import 'track_form_screen.dart';
import 'track_list_screen.dart';

final List<RouteBase> tracksRoutes = [
  GoRoute(
    path: Routes.tracks,
    builder: (context, state) => TrackListScreen(initialReleaseId: state.uri.queryParameters['release']),
  ),
  GoRoute(
    path: '/releases/:id/tracks/new',
    builder: (context, state) => TrackFormScreen(releaseId: state.pathParameters['id']),
  ),
  GoRoute(
    path: '${Routes.trackDetail}/edit',
    builder: (context, state) => TrackFormScreen(trackId: state.pathParameters['id']),
  ),
  GoRoute(
    path: Routes.trackDetail,
    builder: (context, state) => TrackDetailScreen(trackId: state.pathParameters['id']!),
  ),
];
