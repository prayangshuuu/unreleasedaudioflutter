import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/ua_tokens.dart';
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
      builder: (dialogContext) {
        final tokens = dialogContext.ua;
        final textTheme = Theme.of(dialogContext).textTheme;
        return AlertDialog(
          title: Text(log.event),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Response code: ${log.responseCode ?? '—'}'),
                  SizedBox(height: tokens.spaceSm),
                  if (log.payload != null) ...[
                    Text('Payload', style: textTheme.labelLarge),
                    SizedBox(height: tokens.spaceXs),
                    SelectableText(
                      const JsonEncoder.withIndent('  ').convert(log.payload),
                      style: textTheme.bodySmall,
                    ),
                  ],
                  if (log.responseBody != null && log.responseBody!.isNotEmpty) ...[
                    SizedBox(height: tokens.spaceSm),
                    Text('Response body', style: textTheme.labelLarge),
                    SizedBox(height: tokens.spaceXs),
                    SelectableText(log.responseBody!, style: textTheme.bodySmall),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            UAButton.primary(
              label: 'Close',
              expand: false,
              onPressed: () => Navigator.pop(dialogContext),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.ua;

    return Scaffold(
      appBar: AppBar(title: const Text('Delivery logs')),
      body: PaginatedListView<WebhookLog>(
        fetchPage: (page) => ref.read(webhookRepositoryProvider).logs(webhookId, page: page),
        emptyIcon: LucideIcons.receiptText,
        emptyTitle: 'No deliveries yet',
        itemBuilder: (context, log) => UACard(
          onTap: () => _showPayload(context, log),
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              log.successful ? LucideIcons.circleCheck : LucideIcons.circleAlert,
              color: log.successful ? tokens.ink : tokens.mutedInk,
            ),
            title: Text(log.event),
            subtitle: Text(AppFormatters.dateTime(log.createdAt?.toIso8601String())),
            trailing: Text(log.responseCode?.toString() ?? '—'),
          ),
        ),
      ),
    );
  }
}
