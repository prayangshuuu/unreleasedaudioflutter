import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/router/route_names.dart';
import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/widgets/widgets.dart';
import 'webhook_models.dart';
import 'webhook_repository.dart';

class WebhookListScreen extends ConsumerStatefulWidget {
  const WebhookListScreen({super.key});

  @override
  ConsumerState<WebhookListScreen> createState() => _WebhookListScreenState();
}

class _WebhookListScreenState extends ConsumerState<WebhookListScreen> {
  final _listKey = GlobalKey<PaginatedListViewState<Webhook>>();

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;

    return Scaffold(
      appBar: AppBar(title: const Text('Webhooks')),
      body: PaginatedListView<Webhook>(
        key: _listKey,
        fetchPage: (page) => ref.read(webhookRepositoryProvider).list(page: page),
        emptyIcon: LucideIcons.webhook,
        emptyTitle: 'No webhooks yet',
        emptySubtitle: 'Create a subscription to receive event notifications.',
        itemBuilder: (context, webhook) => UACard(
          onTap: () async {
            await context.push('${Routes.webhooks}/${webhook.id}');
            _listKey.currentState?.refresh();
          },
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              LucideIcons.radio,
              size: UAIconSize.md,
              color: webhook.isActive ? tokens.ink : tokens.mutedInk,
            ),
            title: Text(webhook.url, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text('${webhook.events.length} event${webhook.events.length == 1 ? '' : 's'}'),
            trailing: StatusBadge(status: webhook.isActive ? 'active' : 'inactive'),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await context.push('${Routes.webhooks}/new');
          _listKey.currentState?.refresh();
        },
        icon: const Icon(LucideIcons.plus),
        label: const Text('New webhook'),
      ),
    );
  }
}
