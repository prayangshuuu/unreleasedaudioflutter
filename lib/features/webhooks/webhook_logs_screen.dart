import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import 'webhook_models.dart';
import 'webhook_repository.dart';

class WebhookLogsScreen extends ConsumerWidget {
  final int webhookId;

  const WebhookLogsScreen({super.key, required this.webhookId});

  void _showPayload(BuildContext context, WebhookLog log) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(log.event),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Response code: ${log.responseCode ?? '—'}'),
                const SizedBox(height: 8),
                if (log.payload != null) ...[
                  Text('Payload', style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: 4),
                  SelectableText(
                    const JsonEncoder.withIndent('  ').convert(log.payload),
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                  ),
                ],
                if (log.responseBody != null && log.responseBody!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text('Response body', style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: 4),
                  SelectableText(log.responseBody!, style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
                ],
              ],
            ),
          ),
        ),
        actions: [FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Delivery logs')),
      body: PaginatedListView<WebhookLog>(
        fetchPage: (page) => ref.read(webhookRepositoryProvider).logs(webhookId, page: page),
        emptyIcon: Icons.receipt_long_outlined,
        emptyTitle: 'No deliveries yet',
        itemBuilder: (context, log) => Card(
          child: ListTile(
            leading: Icon(
              log.successful ? Icons.check_circle_outline_rounded : Icons.error_outline_rounded,
              color: log.successful ? Colors.green : Theme.of(context).colorScheme.error,
            ),
            title: Text(log.event),
            subtitle: Text(AppFormatters.dateTime(log.createdAt?.toIso8601String())),
            trailing: Text(log.responseCode?.toString() ?? '—'),
            onTap: () => _showPayload(context, log),
          ),
        ),
      ),
    );
  }
}
