import 'package:go_router/go_router.dart';

import '../../core/router/route_names.dart';
import 'faq_screen.dart';

/// Routes for the FAQ feature. Read-only browse — category and article
/// detail navigation happens via in-feature `Navigator.push`, not go_router,
/// since there's no dedicated article-detail path in the shared route registry.
final List<RouteBase> faqsRoutes = [
  GoRoute(path: Routes.faqs, builder: (context, state) => const FaqScreen()),
];
