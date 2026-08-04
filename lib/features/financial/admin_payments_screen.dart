import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import 'models/payment.dart';
import 'repositories/payment_repository.dart';

/// `Routes.adminPayments` — gateway health/stats dashboard, payment list,
/// manual payment recording, retry, and gateway toggles.
class AdminPaymentsScreen extends ConsumerStatefulWidget {
  const AdminPaymentsScreen({super.key});

  @override
  ConsumerState<AdminPaymentsScreen> createState() => _AdminPaymentsScreenState();
}

class _AdminPaymentsScreenState extends ConsumerState<AdminPaymentsScreen> {
  final _listKey = GlobalKey<PaginatedListViewState<Payment>>();
  bool _busy = false;

  Future<void> _retry() async {
    setState(() => _busy = true);
    try {
      await ref.read(paymentRepositoryProvider).retryFailedPayments();
      if (mounted) showAppSnackBar(context, 'Retry started in the background.');
      ref.invalidate(paymentDashboardProvider);
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggleGateway(String gateway, bool enabled) async {
    try {
      await ref.read(paymentRepositoryProvider).toggleGateway(gateway, enabled);
      ref.invalidate(paymentDashboardProvider);
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  Future<void> _recordPayment() async {
    final userIdController = TextEditingController();
    final amountController = TextEditingController();
    final transactionController = TextEditingController();
    final notesController = TextEditingController();
    String status = 'completed';
    DateTime paidAt = DateTime.now();

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Record payment'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: userIdController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'User ID'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Amount', prefixText: r'$ '),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: transactionController,
                  decoration: const InputDecoration(labelText: 'Transaction ID (optional)'),
                ),
                const SizedBox(height: 12),
                TextField(controller: notesController, decoration: const InputDecoration(labelText: 'Notes (optional)')),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: const [
                    DropdownMenuItem(value: 'pending', child: Text('Pending')),
                    DropdownMenuItem(value: 'completed', child: Text('Completed')),
                    DropdownMenuItem(value: 'failed', child: Text('Failed')),
                  ],
                  onChanged: (v) => setDialogState(() => status = v ?? status),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Paid at'),
                  subtitle: Text(AppFormatters.date(paidAt.toIso8601String())),
                  trailing: const Icon(Icons.calendar_today_outlined),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: paidAt,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) setDialogState(() => paidAt = picked);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Record')),
          ],
        ),
      ),
    );

    if (saved != true) return;
    final userId = int.tryParse(userIdController.text.trim());
    final amount = double.tryParse(amountController.text.trim());
    if (userId == null || amount == null) {
      if (mounted) showAppSnackBar(context, 'Enter a valid user ID and amount.', isError: true);
      return;
    }

    try {
      await ref.read(paymentRepositoryProvider).record(
            userId: userId,
            amount: amount,
            transactionId: transactionController.text.trim().isEmpty ? null : transactionController.text.trim(),
            notes: notesController.text.trim().isEmpty ? null : notesController.text.trim(),
            status: status,
            paidAt: paidAt.toIso8601String(),
          );
      if (mounted) showAppSnackBar(context, 'Payment recorded.');
      _listKey.currentState?.refresh();
      ref.invalidate(paymentDashboardProvider);
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dashboardAsync = ref.watch(paymentDashboardProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Payments')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _recordPayment,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Record payment'),
      ),
      body: Column(
        children: [
          AsyncValueView(
            value: dashboardAsync,
            onRetry: () => ref.invalidate(paymentDashboardProvider),
            data: (dashboard) => Padding(
              padding: const EdgeInsets.all(16),
              child: SectionCard(
                title: 'Gateway health',
                trailing: TextButton(onPressed: _busy ? null : _retry, child: const Text('Retry failed')),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LabeledValue(label: 'Unpaid invoices', value: '${dashboard.unpaidCount}'),
                    LabeledValue(label: 'Unpaid total', value: AppFormatters.currency(dashboard.unpaidTotal)),
                    const SizedBox(height: 8),
                    for (final gateway in const ['stripe', 'paypal'])
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(gateway[0].toUpperCase() + gateway.substring(1)),
                        value: dashboard.activeGateways.contains(gateway),
                        onChanged: (v) => _toggleGateway(gateway, v),
                      ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: PaginatedListView<Payment>(
              key: _listKey,
              fetchPage: (page) => ref.read(paymentRepositoryProvider).list(page: page),
              emptyIcon: Icons.payments_outlined,
              emptyTitle: 'No payments recorded',
              itemBuilder: (context, payment) => Card(
                child: ListTile(
                  title: Text(payment.user?.name ?? 'Unknown user'),
                  subtitle: Text('${payment.method} · ${AppFormatters.date(payment.paidAt)}'),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(AppFormatters.currency(payment.amount), style: const TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      StatusBadge(status: payment.status),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
