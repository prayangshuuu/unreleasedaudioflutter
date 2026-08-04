import 'package:go_router/go_router.dart';

import '../../core/router/route_names.dart';
import 'ticket_create_screen.dart';
import 'ticket_detail_screen.dart';
import 'ticket_list_screen.dart';

/// Routes for the Support Tickets feature. `/tickets/new` is a local path
/// (no constant exists in [Routes] for it) — kept here rather than editing
/// the shared route registry, which is out of scope for this feature module.
final List<RouteBase> ticketsRoutes = [
  GoRoute(path: Routes.tickets, builder: (context, state) => const TicketListScreen()),
  GoRoute(path: '/tickets/new', builder: (context, state) => const TicketCreateScreen()),
  GoRoute(
    path: Routes.ticketDetail,
    builder: (context, state) => TicketDetailScreen(ticketId: int.parse(state.pathParameters['id']!)),
  ),
];
