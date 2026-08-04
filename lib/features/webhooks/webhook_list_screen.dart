import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/route_names.dart';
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
    return Scaffold(
      appBar: AppBar(title: const Text('Webhooks')),
      body: PaginatedListView<Webhook>(
        key: _listKey,
        fetchPage: (page) => ref.read(webhookRepositoryProvider).list(page: page),
        emptyIcon: Icons.webhook_outlined,
        emptyTitle: 'No webhooks yet',
        emptySubtitle: 'Create a subscription to receive event notifications.',
        itemBuilder: (context, webhook) => Card(
          child: ListTile(
            leading: Icon(
              webhook.isActive ? Icons.podcasts_rounded : Icons.podcasts_outlined,
              color: webhook.isActive ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.outline,
            ),
            title: Text(webhook.url, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text('${webhook.events.length} event${webhook.events.length == 1 ? '' : 's'}'),
            trailing: StatusBadge(status: webhook.isActive ? 'active' : 'inactive'),
            onTap: () async {
              await context.push('${Routes.webhooks}/${webhook.id}');
              _listKey.currentState?.refresh();
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await context.push('${Routes.webhooks}/new');
          _listKey.currentState?.refresh();
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('New webhook'),
      ),
    );
  }
}
