import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_exception.dart';
import '../../core/router/route_names.dart';
import '../../core/widgets/widgets.dart';
import 'webhook_detail_screen.dart';
import 'webhook_form_screen.dart';
import 'webhook_list_screen.dart';
import 'webhook_logs_screen.dart';
import 'webhook_models.dart';
import 'webhook_repository.dart';

/// Routes for the Webhooks section (available to any authenticated user;
/// scoped server-side to their own subscriptions unless staff).
///
///  - `/webhooks`             -> WebhookListScreen
///  - `/webhooks/new`         -> WebhookFormScreen (create)
///  - `/webhooks/:id`         -> WebhookDetailScreen
///  - `/webhooks/:id/edit`    -> WebhookFormScreen (edit, prefilled via `extra` or refetched)
///  - `/webhooks/:id/logs`    -> WebhookLogsScreen
final List<RouteBase> webhooksRoutes = [
  GoRoute(
    path: Routes.webhooks,
    builder: (context, state) => const WebhookListScreen(),
  ),
  GoRoute(
    path: '/webhooks/new',
    builder: (context, state) => const WebhookFormScreen(),
  ),
  GoRoute(
    path: '/webhooks/:id',
    builder: (context, state) {
      final id = int.parse(state.pathParameters['id']!);
      return WebhookDetailScreen(webhookId: id);
    },
  ),
  GoRoute(
    path: '/webhooks/:id/edit',
    builder: (context, state) {
      final id = int.parse(state.pathParameters['id']!);
      final passedWebhook = state.extra as Webhook?;
      if (passedWebhook != null) {
        return WebhookFormScreen(existing: passedWebhook);
      }
      return Consumer(
        builder: (context, ref, _) {
          final webhookAsync = ref.watch(webhookDetailProvider(id));
          return webhookAsync.when(
            data: (webhook) => WebhookFormScreen(existing: webhook),
            loading: () => const Scaffold(body: LoadingState()),
            error: (error, stack) => Scaffold(
              body: ErrorState(
                message: error is ApiException ? error.message : 'Failed to load webhook.',
                onRetry: () => ref.invalidate(webhookDetailProvider(id)),
              ),
            ),
          );
        },
      );
    },
  ),
  GoRoute(
    path: '/webhooks/:id/logs',
    builder: (context, state) {
      final id = int.parse(state.pathParameters['id']!);
      return WebhookLogsScreen(webhookId: id);
    },
  ),
];
