import 'package:go_router/go_router.dart';

import '../../core/router/route_names.dart';
import 'artist_detail_screen.dart';
import 'artist_form_screen.dart';
import 'artist_list_screen.dart';

/// Routes owned by the Artists module. `artistCreate` is registered before
/// `artistDetail` so the literal `/artists/new` path wins over the `:id`
/// wildcard when spliced into the app router.
final List<RouteBase> artistsRoutes = [
  GoRoute(path: Routes.artists, builder: (context, state) => const ArtistListScreen()),
  GoRoute(path: Routes.artistCreate, builder: (context, state) => const ArtistFormScreen()),
  GoRoute(
    path: Routes.artistDetail,
    builder: (context, state) => ArtistDetailScreen(artistId: state.pathParameters['id']!),
  ),
];
