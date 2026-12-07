import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import 'models/withdrawal_request.dart';
import 'repositories/royalty_repository.dart';

/// Admin queue for approving/rejecting creator withdrawal requests.
class AdminWithdrawalsScreen extends ConsumerStatefulWidget {
  const AdminWithdrawalsScreen({super.key});

  @override
  ConsumerState<AdminWithdrawalsScreen> createState() => _AdminWithdrawalsScreenState();
}

class _AdminWithdrawalsScreenState extends ConsumerState<AdminWithdrawalsScreen> {
  final _listKey = GlobalKey<PaginatedListViewState<WithdrawalRequest>>();
  final _processingIds = <int>{};

  Future<void> _process(WithdrawalRequest withdrawal, {required bool approve}) async {
    String? notes;
    if (!approve) {
      final controller = TextEditingController();
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Reject withdrawal'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(labelText: 'Reason (optional)'),
            maxLines: 3,
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Reject')),
          ],
        ),
      );
      if (confirmed != true) return;
      notes = controller.text.trim();
    } else {
      final confirmed = await confirmDialog(
        context,
        title: 'Approve withdrawal',
        message: 'Approve a payout of ${AppFormatters.currency(withdrawal.amount)} to ${withdrawal.user?.name ?? 'this creator'}?',
        confirmLabel: 'Approve',
        isDestructive: false,
      );
      if (!confirmed) return;
    }

    setState(() => _processingIds.add(withdrawal.id));
    try {
      await ref.read(royaltyRepositoryProvider).processWithdrawal(
            withdrawal.id,
            approve: approve,
            adminNotes: notes,
          );
      if (mounted) {
        showAppSnackBar(context, approve ? 'Withdrawal approved.' : 'Withdrawal rejected.');
        _listKey.currentState?.refresh();
      }
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _processingIds.remove(withdrawal.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Withdrawals queue')),
      body: PaginatedListView<WithdrawalRequest>(
        key: _listKey,
        fetchPage: (page) => ref.read(royaltyRepositoryProvider).withdrawals(page: page),
        emptyIcon: LucideIcons.handCoins,
        emptyTitle: 'No payout requests yet.',
        itemBuilder: (context, w) {
          final busy = _processingIds.contains(w.id);
          return UACard(
            padding: EdgeInsets.all(tokens.spaceBase),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(w.user?.name ?? 'Unknown creator', style: textTheme.titleSmall),
                    ),
                    StatusBadge(status: w.status),
                  ],
                ),
                SizedBox(height: tokens.spaceXs),
                Text(AppFormatters.currency(w.amount), style: textTheme.titleMedium),
                if (w.payoutMethod != null) Text(w.payoutMethod!.displayName),
                Text(
                  AppFormatters.dateTime(w.createdAt),
                  style: textTheme.bodySmall?.copyWith(color: tokens.mutedInk),
                ),
                if (w.adminNotes != null && w.adminNotes!.isNotEmpty) ...[
                  SizedBox(height: tokens.spaceXs),
                  Text('Note: ${w.adminNotes}', style: textTheme.bodySmall),
                ],
                if (w.status == 'pending') ...[
                  SizedBox(height: tokens.spaceMd),
                  Row(
                    children: [
                      Expanded(
                        child: UAButton.ghost(
                          label: 'Reject',
                          isLoading: busy,
                          onPressed: busy ? null : () => _process(w, approve: false),
                        ),
                      ),
                      SizedBox(width: tokens.spaceMd),
                      Expanded(
                        child: UAButton.primary(
                          label: 'Approve',
                          isLoading: busy,
                          onPressed: busy ? null : () => _process(w, approve: true),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
