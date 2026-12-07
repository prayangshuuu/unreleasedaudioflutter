import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/api/api_exception.dart';
import '../../core/router/route_names.dart';
import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/widgets/widgets.dart';
import 'repositories/billing_repository.dart';

/// `Routes.billing` — the authenticated customer's own billing profile.
class BillingProfileScreen extends ConsumerStatefulWidget {
  const BillingProfileScreen({super.key});

  @override
  ConsumerState<BillingProfileScreen> createState() => _BillingProfileScreenState();
}

class _BillingProfileScreenState extends ConsumerState<BillingProfileScreen> {
  final _addressController = TextEditingController();
  final _countryController = TextEditingController();
  final _vatController = TextEditingController();
  bool _initialized = false;
  bool _saving = false;

  @override
  void dispose() {
    _addressController.dispose();
    _countryController.dispose();
    _vatController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_countryController.text.trim().isEmpty) {
      showAppSnackBar(context, 'Billing country is required.', isError: true);
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(billingRepositoryProvider).updateBillingProfile(
            billingAddress: _addressController.text.trim().isEmpty ? null : _addressController.text.trim(),
            billingCountry: _countryController.text.trim(),
            vatNumber: _vatController.text.trim().isEmpty ? null : _vatController.text.trim(),
          );
      if (mounted) showAppSnackBar(context, 'Billing profile updated.');
      ref.invalidate(billingProfileProvider);
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final overviewAsync = ref.watch(billingProfileProvider);
    final tokens = context.ua;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Billing profile'),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.fileText, size: UAIconSize.md),
            tooltip: 'Tax information',
            onPressed: () => context.push(Routes.taxInfo),
          ),
        ],
      ),
      body: AsyncValueView(
        value: overviewAsync,
        onRetry: () => ref.invalidate(billingProfileProvider),
        data: (overview) {
          if (!_initialized) {
            _addressController.text = overview.profile.billingAddress ?? '';
            _countryController.text = overview.profile.billingCountry ?? '';
            _vatController.text = overview.profile.vatNumber ?? '';
            _initialized = true;
          }
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (overview.taxEnabled)
                  SectionCard(
                    title: overview.taxLabel,
                    child: Text(
                      overview.appliedTaxRate != null
                          ? 'Applied rate: ${overview.appliedTaxRate}%'
                          : 'No tax rate configured.',
                    ),
                  ),
                if (overview.taxEnabled) SizedBox(height: tokens.spaceBase),
                TextField(
                  controller: _addressController,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Billing address'),
                ),
                SizedBox(height: tokens.spaceMd),
                TextField(
                  controller: _countryController,
                  decoration: const InputDecoration(labelText: 'Billing country *'),
                ),
                SizedBox(height: tokens.spaceMd),
                TextField(
                  controller: _vatController,
                  decoration: const InputDecoration(labelText: 'VAT number (optional)'),
                ),
                SizedBox(height: tokens.spaceLg),
                UAButton.primary(label: 'Save billing profile', onPressed: _save, isLoading: _saving),
                SizedBox(height: tokens.spaceMd),
                UAButton.ghost(
                  label: 'Tax information',
                  icon: LucideIcons.fileText,
                  onPressed: () => context.push(Routes.taxInfo),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
