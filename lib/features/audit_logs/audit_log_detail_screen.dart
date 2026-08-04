import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import 'audit_log_repository.dart';

class AuditLogDetailScreen extends ConsumerWidget {
  final int logId;

  const AuditLogDetailScreen({super.key, required this.logId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logAsync = ref.watch(auditLogDetailProvider(logId));

    return Scaffold(
      appBar: AppBar(title: const Text('Audit log entry')),
      body: AsyncValueView(
        value: logAsync,
        onRetry: () => ref.invalidate(auditLogDetailProvider(logId)),
        data: (log) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SectionCard(
              title: 'Details',
              child: Column(
                children: [
                  LabeledValue(label: 'Action', value: log.action),
                  LabeledValue(label: 'When', value: AppFormatters.dateTime(log.createdAt?.toIso8601String())),
                  LabeledValue(label: 'Actor', value: log.actor != null ? '${log.actor!.name} (${log.actor!.email})' : '—'),
                  LabeledValue(label: 'Label', value: log.label?.name ?? '—'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SectionCard(
              title: 'Metadata',
              child: log.metadata == null || log.metadata!.isEmpty
                  ? const Text('No additional metadata.')
                  : Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: SelectableText(
                        const JsonEncoder.withIndent('  ').convert(log.metadata),
                        style: const TextStyle(fontFamily: 'monospace', fontSize: 12.5),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
