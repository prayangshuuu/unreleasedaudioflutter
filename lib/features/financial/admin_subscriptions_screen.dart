import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import 'models/plan_summary.dart';
import 'models/subscription.dart';
import 'repositories/subscription_repository.dart';

/// `Routes.adminSubscriptions` — list every subscription with
/// pause/resume/cancel/downgrade/delete actions, plus an "assign" flow that
/// picks a user then a plan.
class AdminSubscriptionsScreen extends ConsumerStatefulWidget {
  const AdminSubscriptionsScreen({super.key});

  @override
  ConsumerState<AdminSubscriptionsScreen> createState() => _AdminSubscriptionsScreenState();
}

class _AdminSubscriptionsScreenState extends ConsumerState<AdminSubscriptionsScreen> {
  final _busyIds = <int>{};

  Future<void> _runAction(int id, Future<void> Function() action, String successMessage) async {
    setState(() => _busyIds.add(id));
    try {
      await action();
      if (mounted) showAppSnackBar(context, successMessage);
      ref.invalidate(subscriptionListProvider);
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busyIds.remove(id));
    }
  }

  Future<void> _openAssignFlow() async {
    final user = await showModalBottomSheet<AssignableUser>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _AssignableUserPicker(),
    );
    if (user == null || !mounted) return;

    try {
      final form = await ref.read(subscriptionRepositoryProvider).assignmentForm(user.id);
      if (!mounted) return;
      if (!form.subscriptionsEnabled) {
        showAppSnackBar(context, 'Subscriptions are disabled by system settings.', isError: true);
        return;
      }
      final assigned = await showDialog<bool>(
        context: context,
        builder: (context) => _AssignSubscriptionDialog(user: user, form: form),
      );
      if (assigned == true) ref.invalidate(subscriptionListProvider);
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final subscriptionsAsync = ref.watch(subscriptionListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Subscriptions')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAssignFlow,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Assign'),
      ),
      body: AsyncValueView(
        value: subscriptionsAsync,
        onRetry: () => ref.invalidate(subscriptionListProvider),
        isEmpty: (list) => list.isEmpty,
        emptyBuilder: (context) => const EmptyState(icon: Icons.subscriptions_outlined, title: 'No subscriptions yet'),
        data: (subscriptions) => RefreshIndicator(
          onRefresh: () async => ref.invalidate(subscriptionListProvider),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: subscriptions.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final s = subscriptions[index];
              final busy = _busyIds.contains(s.id);
              return Card(
                child: ListTile(
                  title: Text(s.user?.name ?? 'Unknown user'),
                  subtitle: Text(s.planName ?? 'No plan'),
                  trailing: busy
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            StatusBadge(status: s.status),
                            PopupMenuButton<String>(
                              onSelected: (action) => _handleAction(s, action),
                              itemBuilder: (context) => [
                                if (s.status != 'paused') const PopupMenuItem(value: 'pause', child: Text('Pause')),
                                if (s.status != 'active') const PopupMenuItem(value: 'resume', child: Text('Resume')),
                                if (s.status != 'canceled') const PopupMenuItem(value: 'cancel', child: Text('Cancel')),
                                const PopupMenuItem(value: 'downgrade', child: Text('Force downgrade')),
                                const PopupMenuItem(value: 'delete', child: Text('Delete')),
                              ],
                            ),
                          ],
                        ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _handleAction(Subscription s, String action) async {
    final repo = ref.read(subscriptionRepositoryProvider);
    switch (action) {
      case 'pause':
        await _runAction(s.id, () => repo.pause(s.id), 'Subscription paused.');
        break;
      case 'resume':
        await _runAction(s.id, () => repo.resume(s.id), 'Subscription resumed.');
        break;
      case 'cancel':
        final confirmed = await confirmDialog(context, title: 'Cancel subscription', message: 'Cancel this subscription?');
        if (confirmed) await _runAction(s.id, () => repo.cancel(s.id), 'Subscription canceled.');
        break;
      case 'downgrade':
        final confirmed = await confirmDialog(
          context,
          title: 'Force downgrade',
          message: 'Force-downgrade this subscription? This is audit-logged.',
        );
        if (confirmed) await _runAction(s.id, () => repo.downgrade(s.id), 'Subscription downgraded.');
        break;
      case 'delete':
        final confirmed = await confirmDialog(context, title: 'Delete subscription', message: 'Permanently delete this subscription?');
        if (confirmed) await _runAction(s.id, () => repo.delete(s.id), 'Subscription deleted.');
        break;
    }
  }
}

class _AssignableUserPicker extends ConsumerStatefulWidget {
  @override
  ConsumerState<_AssignableUserPicker> createState() => _AssignableUserPickerState();
}

class _AssignableUserPickerState extends ConsumerState<_AssignableUserPicker> {
  final _listKey = GlobalKey<PaginatedListViewState<AssignableUser>>();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.7,
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Select a user', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          ),
          Expanded(
            child: PaginatedListView<AssignableUser>(
              key: _listKey,
              fetchPage: (page) => ref.read(subscriptionRepositoryProvider).assignableUsers(page: page),
              emptyIcon: Icons.person_off_outlined,
              emptyTitle: 'No assignable users',
              itemBuilder: (context, user) => ListTile(
                title: Text(user.name),
                subtitle: Text(user.email),
                trailing: user.currentPlanName != null ? Text(user.currentPlanName!) : null,
                onTap: () => Navigator.of(context).pop(user),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AssignSubscriptionDialog extends ConsumerStatefulWidget {
  final AssignableUser user;
  final SubscriptionAssignmentForm form;

  const _AssignSubscriptionDialog({required this.user, required this.form});

  @override
  ConsumerState<_AssignSubscriptionDialog> createState() => _AssignSubscriptionDialogState();
}

class _AssignSubscriptionDialogState extends ConsumerState<_AssignSubscriptionDialog> {
  PlanSummary? _selectedPlan;
  String _status = 'active';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final currentPlanId = widget.form.currentSubscription?.planId;
    final matches = widget.form.plans.where((p) => p.id == currentPlanId);
    _selectedPlan = matches.isNotEmpty ? matches.first : (widget.form.plans.isNotEmpty ? widget.form.plans.first : null);
    _status = widget.form.currentSubscription?.status ?? 'active';
  }

  Future<void> _submit() async {
    if (_selectedPlan == null) return;
    setState(() => _saving = true);
    try {
      await ref.read(subscriptionRepositoryProvider).assign(
            userId: widget.user.id,
            planId: _selectedPlan!.id,
            status: _status,
          );
      if (mounted) {
        showAppSnackBar(context, 'Subscription assigned.');
        Navigator.of(context).pop(true);
      }
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Assign plan · ${widget.user.name}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<PlanSummary>(
            initialValue: _selectedPlan,
            decoration: const InputDecoration(labelText: 'Plan'),
            items: [
              for (final p in widget.form.plans)
                DropdownMenuItem(value: p, child: Text('${p.name} · ${AppFormatters.currency(p.monthlyPrice)}/mo')),
            ],
            onChanged: (v) => setState(() => _selectedPlan = v),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _status,
            decoration: const InputDecoration(labelText: 'Status'),
            items: const [
              DropdownMenuItem(value: 'active', child: Text('Active')),
              DropdownMenuItem(value: 'trial', child: Text('Trial')),
              DropdownMenuItem(value: 'paused', child: Text('Paused')),
              DropdownMenuItem(value: 'canceled', child: Text('Canceled')),
            ],
            onChanged: (v) => setState(() => _status = v ?? _status),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        FilledButton(onPressed: _saving ? null : _submit, child: const Text('Assign')),
      ],
    );
  }
}
