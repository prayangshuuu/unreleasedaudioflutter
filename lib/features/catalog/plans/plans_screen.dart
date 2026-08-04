import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/widgets/widgets.dart';
import '../../../models/paginated.dart';
import 'plan_model.dart';
import 'plan_repository.dart';

class PlansScreen extends ConsumerStatefulWidget {
  const PlansScreen({super.key});

  @override
  ConsumerState<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends ConsumerState<PlansScreen> {
  final _listKey = GlobalKey<PaginatedListViewState<PlanModel>>();

  Future<Paginated<PlanModel>> _fetchPage(int page) async {
    final items = await ref.read(planRepositoryProvider).list();
    return Paginated<PlanModel>(items: items, currentPage: 1, lastPage: 1, total: items.length);
  }

  Future<void> _delete(PlanModel plan) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Delete plan',
      message: 'Delete "${plan.name}"? This cannot be undone.',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;

    try {
      await ref.read(planRepositoryProvider).delete(plan.id);
      if (mounted) showAppSnackBar(context, 'Plan deleted.');
      _listKey.currentState?.refresh();
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  String _price(PlanModel plan) {
    final monthly = plan.monthlyPrice != null ? '\$${plan.monthlyPrice!.toStringAsFixed(2)}/mo' : null;
    final yearly = plan.yearlyPrice != null ? '\$${plan.yearlyPrice!.toStringAsFixed(2)}/yr' : null;
    return [if (monthly != null) monthly, if (yearly != null) yearly].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = ref.watch(authProviderUserOrThrow).isAdmin;

    return Scaffold(
      appBar: AppBar(title: const Text('Plans')),
      floatingActionButton: isAdmin
          ? FloatingActionButton(
              onPressed: () async {
                await context.push('/admin/catalog/plans/new');
                _listKey.currentState?.refresh();
              },
              child: const Icon(Icons.add),
            )
          : null,
      body: PaginatedListView<PlanModel>(
        key: _listKey,
        fetchPage: _fetchPage,
        emptyIcon: Icons.workspace_premium_outlined,
        emptyTitle: 'No plans yet',
        itemBuilder: (context, plan) => Card(
          child: ListTile(
            title: Text(plan.name),
            subtitle: Text(_price(plan).isEmpty ? 'Free' : _price(plan)),
            trailing: isAdmin
                ? IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _delete(plan),
                  )
                : const Icon(Icons.chevron_right),
            onTap: isAdmin
                ? () async {
                    await context.push('/admin/catalog/plans/${plan.id}');
                    _listKey.currentState?.refresh();
                  }
                : null,
          ),
        ),
      ),
    );
  }
}
