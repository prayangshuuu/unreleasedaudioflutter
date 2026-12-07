import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import 'audit_log_repository.dart';

class AuditLogDetailScreen extends ConsumerWidget {
  final int logId;

  const AuditLogDetailScreen({super.key, required this.logId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logAsync = ref.watch(auditLogDetailProvider(logId));
    final tokens = context.ua;

    return Scaffold(
      appBar: AppBar(title: const Text('Audit log entry')),
      body: AsyncValueView(
        value: logAsync,
        onRetry: () => ref.invalidate(auditLogDetailProvider(logId)),
        data: (log) => ListView(
          padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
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
            SizedBox(height: tokens.spaceBase),
            SectionCard(
              title: 'Metadata',
              child: log.metadata == null || log.metadata!.isEmpty
                  ? const Text('No additional metadata.')
                  : Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(tokens.spaceMd),
                      decoration: BoxDecoration(
                        color: tokens.chipFill,
                        borderRadius: UARadius.smAll,
                      ),
                      child: SelectableText(
                        const JsonEncoder.withIndent('  ').convert(log.metadata),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
