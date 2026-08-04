import 'package:go_router/go_router.dart';

import 'label_invitations_screen.dart';
import 'label_team_screen.dart';

/// Routes for a label's team & invitations, nested under the label detail
/// flow another agent owns. `labelId` is the label's `public_id`.
///
///  - `/labels/:id/team`         -> LabelTeamScreen
///  - `/labels/:id/invitations`  -> LabelInvitationsScreen
///
/// Not registered as `StatefulShellRoute` children — these are plain pushed
/// routes, so link to them from the Labels detail screen with e.g.
/// `context.push('/labels/${label.id}/team')`.
final List<RouteBase> labelTeamRoutes = [
  GoRoute(
    path: '/labels/:id/team',
    builder: (context, state) {
      final labelId = state.pathParameters['id']!;
      return LabelTeamScreen(labelId: labelId);
    },
  ),
  GoRoute(
    path: '/labels/:id/invitations',
    builder: (context, state) {
      final labelId = state.pathParameters['id']!;
      return LabelInvitationsScreen(labelId: labelId);
    },
  ),
];
