import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/router/route_names.dart';
import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import 'audit_log_models.dart';
import 'audit_log_repository.dart';

class AuditLogListScreen extends ConsumerStatefulWidget {
  const AuditLogListScreen({super.key});

  @override
  ConsumerState<AuditLogListScreen> createState() => _AuditLogListScreenState();
}

class _AuditLogListScreenState extends ConsumerState<AuditLogListScreen> {
  final _listKey = GlobalKey<PaginatedListViewState<AuditLog>>();
  final _actionController = TextEditingController();
  DateTime? _dateFrom;
  DateTime? _dateTo;

  @override
  void dispose() {
    _actionController.dispose();
    super.dispose();
  }

  String? _isoDate(DateTime? d) => d == null ? null : '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _pickDate({required bool isFrom}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: (isFrom ? _dateFrom : _dateTo) ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked == null) return;
    setState(() {
      if (isFrom) {
        _dateFrom = picked;
      } else {
        _dateTo = picked;
      }
    });
    _listKey.currentState?.refresh();
  }

  void _clearFilters() {
    setState(() {
      _actionController.clear();
      _dateFrom = null;
      _dateTo = null;
    });
    _listKey.currentState?.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;

    return Scaffold(
      appBar: AppBar(title: const Text('Audit logs')),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(left: tokens.screenHorizontal, top: tokens.spaceMd, right: tokens.screenHorizontal),
            child: Column(
              children: [
                TextField(
                  controller: _actionController,
                  decoration: InputDecoration(
                    labelText: 'Filter by action',
                    isDense: true,
                    prefixIcon: const Icon(LucideIcons.filter),
                    suffixIcon: IconButton(
                      icon: const Icon(LucideIcons.x),
                      onPressed: _clearFilters,
                    ),
                  ),
                  onSubmitted: (_) => _listKey.currentState?.refresh(),
                ),
                SizedBox(height: tokens.spaceSm),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickDate(isFrom: true),
                        icon: const Icon(LucideIcons.calendar, size: UAIconSize.sm),
                        label: Text(_dateFrom == null ? 'From' : AppFormatters.date(_dateFrom!.toIso8601String())),
                      ),
                    ),
                    SizedBox(width: tokens.spaceSm),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickDate(isFrom: false),
                        icon: const Icon(LucideIcons.calendar, size: UAIconSize.sm),
                        label: Text(_dateTo == null ? 'To' : AppFormatters.date(_dateTo!.toIso8601String())),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: PaginatedListView<AuditLog>(
              key: _listKey,
              fetchPage: (page) => ref.read(auditLogRepositoryProvider).list(
                    page: page,
                    action: _actionController.text,
                    dateFrom: _isoDate(_dateFrom),
                    dateTo: _isoDate(_dateTo),
                  ),
              emptyIcon: LucideIcons.receiptText,
              emptyTitle: 'No audit log entries',
              itemBuilder: (context, log) => UACard(
                onTap: () => context.push('${Routes.adminAuditLogs}/${log.id}'),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: tokens.chipFill,
                    foregroundColor: tokens.chipText,
                    child: const Icon(LucideIcons.history, size: UAIconSize.sm),
                  ),
                  title: Text(log.action, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(
                    [
                      if (log.actor != null) log.actor!.name,
                      AppFormatters.dateTime(log.createdAt?.toIso8601String()),
                    ].join(' · '),
                  ),
                  trailing: const Icon(LucideIcons.chevronRight),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
