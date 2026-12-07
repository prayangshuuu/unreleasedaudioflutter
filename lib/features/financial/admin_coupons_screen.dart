import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import 'models/coupon.dart';
import 'repositories/coupon_repository.dart';

/// `Routes.adminCoupons` — full coupon CRUD.
class AdminCouponsScreen extends ConsumerStatefulWidget {
  const AdminCouponsScreen({super.key});

  @override
  ConsumerState<AdminCouponsScreen> createState() => _AdminCouponsScreenState();
}

class _AdminCouponsScreenState extends ConsumerState<AdminCouponsScreen> {
  final _listKey = GlobalKey<PaginatedListViewState<Coupon>>();

  Future<void> _openForm({Coupon? existing}) async {
    final codeController = TextEditingController(text: existing?.code ?? '');
    final valueController = TextEditingController(text: existing != null ? existing.value.toString() : '');
    final currencyController = TextEditingController(text: existing?.currency ?? '');
    final maxUsesController = TextEditingController(text: existing?.maxUses?.toString() ?? '');
    String type = existing?.type ?? 'percentage';
    bool isActive = existing?.isActive ?? true;
    DateTime? expiresAt = existing?.expiresAt != null ? DateTime.tryParse(existing!.expiresAt!) : null;

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'Create coupon' : 'Edit coupon'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: codeController, decoration: const InputDecoration(labelText: 'Code')),
                SizedBox(height: context.ua.spaceMd),
                DropdownButtonFormField<String>(
                  initialValue: type,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: const [
                    DropdownMenuItem(value: 'percentage', child: Text('Percentage')),
                    DropdownMenuItem(value: 'fixed', child: Text('Fixed amount')),
                  ],
                  onChanged: (v) => setDialogState(() => type = v ?? type),
                ),
                SizedBox(height: context.ua.spaceMd),
                TextField(
                  controller: valueController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Value'),
                ),
                SizedBox(height: context.ua.spaceMd),
                TextField(controller: currencyController, decoration: const InputDecoration(labelText: 'Currency (optional)')),
                SizedBox(height: context.ua.spaceMd),
                TextField(
                  controller: maxUsesController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Max uses (optional)'),
                ),
                SizedBox(height: context.ua.spaceMd),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Expires at'),
                  subtitle: Text(expiresAt != null ? AppFormatters.date(expiresAt!.toIso8601String()) : 'No expiry'),
                  trailing: const Icon(LucideIcons.calendar, size: UAIconSize.md),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: expiresAt ?? DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) setDialogState(() => expiresAt = picked);
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Active'),
                  value: isActive,
                  onChanged: (v) => setDialogState(() => isActive = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            UAButton.primary(label: 'Save', expand: false, onPressed: () => Navigator.pop(context, true)),
          ],
        ),
      ),
    );

    if (saved != true) return;
    final value = double.tryParse(valueController.text.trim());
    if (codeController.text.trim().isEmpty || value == null) {
      if (mounted) showAppSnackBar(context, 'Enter a code and a valid value.', isError: true);
      return;
    }

    try {
      final repo = ref.read(couponRepositoryProvider);
      if (existing == null) {
        await repo.create(
          code: codeController.text.trim(),
          type: type,
          value: value,
          currency: currencyController.text.trim().isEmpty ? null : currencyController.text.trim(),
          maxUses: int.tryParse(maxUsesController.text.trim()),
          expiresAt: expiresAt?.toIso8601String(),
          isActive: isActive,
        );
      } else {
        await repo.update(
          existing.id,
          code: codeController.text.trim(),
          type: type,
          value: value,
          currency: currencyController.text.trim().isEmpty ? null : currencyController.text.trim(),
          maxUses: int.tryParse(maxUsesController.text.trim()),
          expiresAt: expiresAt?.toIso8601String(),
          isActive: isActive,
        );
      }
      if (mounted) showAppSnackBar(context, existing == null ? 'Coupon created.' : 'Coupon updated.');
      _listKey.currentState?.refresh();
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  Future<void> _delete(Coupon coupon) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Delete coupon',
      message: 'Delete coupon "${coupon.code}"?',
      confirmLabel: 'Delete',
    );
    if (!confirmed) return;
    try {
      await ref.read(couponRepositoryProvider).delete(coupon.id);
      if (mounted) showAppSnackBar(context, 'Coupon deleted.');
      _listKey.currentState?.refresh();
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Coupons')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(LucideIcons.plus, size: UAIconSize.md),
        label: const Text('New coupon'),
      ),
      body: PaginatedListView<Coupon>(
        key: _listKey,
        fetchPage: (page) => ref.read(couponRepositoryProvider).list(page: page),
        emptyIcon: LucideIcons.tag,
        emptyTitle: 'No coupons yet.',
        itemBuilder: (context, coupon) => Card(
          child: ListTile(
            title: Text(coupon.code, style: textTheme.titleSmall),
            subtitle: Text('${coupon.valueLabel} · used ${coupon.timesUsed}${coupon.maxUses != null ? '/${coupon.maxUses}' : ''}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                StatusBadge(status: coupon.isActive ? (coupon.isValid ? 'active' : 'expired') : 'inactive'),
                PopupMenuButton<String>(
                  onSelected: (action) {
                    if (action == 'edit') _openForm(existing: coupon);
                    if (action == 'delete') _delete(coupon);
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
