import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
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
    return Scaffold(
      appBar: AppBar(title: const Text('Withdrawals queue')),
      body: PaginatedListView<WithdrawalRequest>(
        key: _listKey,
        fetchPage: (page) => ref.read(royaltyRepositoryProvider).withdrawals(page: page),
        emptyIcon: Icons.request_quote_outlined,
        emptyTitle: 'No withdrawal requests',
        itemBuilder: (context, w) {
          final busy = _processingIds.contains(w.id);
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(w.user?.name ?? 'Unknown creator',
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                      ),
                      StatusBadge(status: w.status),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(AppFormatters.currency(w.amount),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                  if (w.payoutMethod != null) Text(w.payoutMethod!.displayName),
                  Text(AppFormatters.dateTime(w.createdAt),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.outline)),
                  if (w.adminNotes != null && w.adminNotes!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text('Note: ${w.adminNotes}', style: Theme.of(context).textTheme.bodySmall),
                  ],
                  if (w.status == 'pending') ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: AppOutlinedButton(
                            label: 'Reject',
                            isLoading: busy,
                            onPressed: busy ? null : () => _process(w, approve: false),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppButton(
                            label: 'Approve',
                            color: const Color(0xFF2ECC71),
                            isLoading: busy,
                            onPressed: busy ? null : () => _process(w, approve: true),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
