import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import 'models/payout_method.dart';
import 'repositories/financial_repository.dart';

/// Submit-a-withdrawal screen. If the creator has no payout method yet, it
/// leads with the "add payout method" form; otherwise it's amount + method
/// picker, with a way to add another method from the same screen.
class WithdrawalScreen extends ConsumerStatefulWidget {
  const WithdrawalScreen({super.key});

  @override
  ConsumerState<WithdrawalScreen> createState() => _WithdrawalScreenState();
}

class _WithdrawalScreenState extends ConsumerState<WithdrawalScreen> {
  bool _addingMethod = false;

  @override
  Widget build(BuildContext context) {
    final balanceAsync = ref.watch(financialBalanceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Withdraw funds')),
      body: AsyncValueView(
        value: balanceAsync,
        onRetry: () => ref.invalidate(financialBalanceProvider),
        data: (balance) {
          final showAddMethod = _addingMethod || balance.payoutMethods.isEmpty;
          final tokens = context.ua;
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
            child: showAddMethod
                ? _AddPayoutMethodForm(
                    canCancel: balance.payoutMethods.isNotEmpty,
                    onCancel: () => setState(() => _addingMethod = false),
                    onAdded: () {
                      setState(() => _addingMethod = false);
                      ref.invalidate(financialBalanceProvider);
                    },
                  )
                : _WithdrawForm(
                    withdrawableBalance: balance.withdrawableBalance,
                    payoutMethods: balance.payoutMethods,
                    onAddMethod: () => setState(() => _addingMethod = true),
                  ),
          );
        },
      ),
    );
  }
}

class _WithdrawForm extends ConsumerStatefulWidget {
  final double withdrawableBalance;
  final List<PayoutMethod> payoutMethods;
  final VoidCallback onAddMethod;

  const _WithdrawForm({
    required this.withdrawableBalance,
    required this.payoutMethods,
    required this.onAddMethod,
  });

  @override
  ConsumerState<_WithdrawForm> createState() => _WithdrawFormState();
}

class _WithdrawFormState extends ConsumerState<_WithdrawForm> {
  final _amountController = TextEditingController();
  int? _selectedMethodId;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final primary = widget.payoutMethods.where((m) => m.isPrimary).toList();
    _selectedMethodId = (primary.isNotEmpty ? primary.first : widget.payoutMethods.first).id;
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      showAppSnackBar(context, 'Enter a valid amount.', isError: true);
      return;
    }
    if (_selectedMethodId == null) {
      showAppSnackBar(context, 'Select a payout method.', isError: true);
      return;
    }

    setState(() => _busy = true);
    try {
      await ref.read(financialRepositoryProvider).withdraw(amount: amount, payoutMethodId: _selectedMethodId!);
      ref.invalidate(financialBalanceProvider);
      if (mounted) {
        showAppSnackBar(context, 'Withdrawal request submitted.');
        Navigator.of(context).pop();
      }
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.fieldError('amount') ?? e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionCard(
          title: 'Withdrawable balance',
          child: Text(
            AppFormatters.currency(widget.withdrawableBalance),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        SizedBox(height: tokens.spaceBase),
        TextField(
          controller: _amountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Amount', prefixText: r'$ '),
        ),
        SizedBox(height: tokens.spaceBase),
        DropdownButtonFormField<int>(
          initialValue: _selectedMethodId,
          decoration: const InputDecoration(labelText: 'Payout method'),
          items: [
            for (final m in widget.payoutMethods) DropdownMenuItem(value: m.id, child: Text(m.displayName)),
          ],
          onChanged: (v) => setState(() => _selectedMethodId = v),
        ),
        SizedBox(height: tokens.spaceSm),
        TextButton.icon(
          onPressed: widget.onAddMethod,
          icon: const Icon(LucideIcons.plus, size: UAIconSize.sm),
          label: const Text('Add a new payout method'),
        ),
        SizedBox(height: tokens.spaceBase),
        UAButton.primary(label: 'Request payout', onPressed: _submit, isLoading: _busy),
      ],
    );
  }
}

class _AddPayoutMethodForm extends ConsumerStatefulWidget {
  final bool canCancel;
  final VoidCallback onCancel;
  final VoidCallback onAdded;

  const _AddPayoutMethodForm({required this.canCancel, required this.onCancel, required this.onAdded});

  @override
  ConsumerState<_AddPayoutMethodForm> createState() => _AddPayoutMethodFormState();
}

class _AddPayoutMethodFormState extends ConsumerState<_AddPayoutMethodForm> {
  String _methodType = 'banking';
  final _holderController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _swiftController = TextEditingController();
  final _routingController = TextEditingController();
  final _bankCityController = TextEditingController();
  final _countryController = TextEditingController();
  final _mobileController = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _holderController.dispose();
    _accountNumberController.dispose();
    _bankNameController.dispose();
    _swiftController.dispose();
    _routingController.dispose();
    _bankCityController.dispose();
    _countryController.dispose();
    _mobileController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_holderController.text.trim().isEmpty) {
      showAppSnackBar(context, 'Account holder name is required.', isError: true);
      return;
    }
    if (_methodType == 'banking' &&
        (_accountNumberController.text.trim().isEmpty || _bankNameController.text.trim().isEmpty)) {
      showAppSnackBar(context, 'Account number and bank name are required for bank transfers.', isError: true);
      return;
    }
    if (_methodType != 'banking' && _mobileController.text.trim().isEmpty) {
      showAppSnackBar(context, 'Mobile number is required for ${_methodType == 'bkash' ? 'bKash' : 'Nagad'}.',
          isError: true);
      return;
    }

    setState(() => _busy = true);
    try {
      await ref.read(financialRepositoryProvider).addPayoutMethod(
            methodType: _methodType,
            accountHolderName: _holderController.text.trim(),
            accountNumber: _accountNumberController.text.trim().isEmpty ? null : _accountNumberController.text.trim(),
            bankName: _bankNameController.text.trim().isEmpty ? null : _bankNameController.text.trim(),
            swiftCode: _swiftController.text.trim().isEmpty ? null : _swiftController.text.trim(),
            branchRoutingNumber: _routingController.text.trim().isEmpty ? null : _routingController.text.trim(),
            bankCity: _bankCityController.text.trim().isEmpty ? null : _bankCityController.text.trim(),
            country: _countryController.text.trim().isEmpty ? null : _countryController.text.trim(),
            mobileNumber: _mobileController.text.trim().isEmpty ? null : _mobileController.text.trim(),
          );
      if (mounted) {
        showAppSnackBar(context, 'Payout method added.');
        widget.onAdded();
      }
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Add a payout method', style: Theme.of(context).textTheme.titleMedium),
        SizedBox(height: tokens.spaceMd),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'banking', label: Text('Bank')),
            ButtonSegment(value: 'bkash', label: Text('bKash')),
            ButtonSegment(value: 'nagad', label: Text('Nagad')),
          ],
          selected: {_methodType},
          onSelectionChanged: (s) => setState(() => _methodType = s.first),
        ),
        SizedBox(height: tokens.spaceBase),
        TextField(
          controller: _holderController,
          decoration: const InputDecoration(labelText: 'Account holder name'),
        ),
        SizedBox(height: tokens.spaceMd),
        if (_methodType == 'banking') ...[
          TextField(controller: _bankNameController, decoration: const InputDecoration(labelText: 'Bank name')),
          SizedBox(height: tokens.spaceMd),
          TextField(
              controller: _accountNumberController, decoration: const InputDecoration(labelText: 'Account number')),
          SizedBox(height: tokens.spaceMd),
          TextField(controller: _swiftController, decoration: const InputDecoration(labelText: 'SWIFT code (optional)')),
          SizedBox(height: tokens.spaceMd),
          TextField(
              controller: _routingController,
              decoration: const InputDecoration(labelText: 'Branch / routing number (optional)')),
          SizedBox(height: tokens.spaceMd),
          TextField(controller: _bankCityController, decoration: const InputDecoration(labelText: 'Bank city (optional)')),
          SizedBox(height: tokens.spaceMd),
          TextField(controller: _countryController, decoration: const InputDecoration(labelText: 'Country (optional)')),
        ] else ...[
          TextField(
            controller: _mobileController,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(labelText: '${_methodType == 'bkash' ? 'bKash' : 'Nagad'} number'),
          ),
        ],
        SizedBox(height: tokens.spaceLg),
        Row(
          children: [
            if (widget.canCancel) ...[
              Expanded(child: UAButton.ghost(label: 'Cancel', onPressed: widget.onCancel)),
              SizedBox(width: tokens.spaceMd),
            ],
            Expanded(child: UAButton.primary(label: 'Save method', onPressed: _submit, isLoading: _busy)),
          ],
        ),
      ],
    );
  }
}
