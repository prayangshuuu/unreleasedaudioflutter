import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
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
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionCard(
          title: 'Withdrawable balance',
          child: Text(
            AppFormatters.currency(widget.withdrawableBalance),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _amountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Amount', prefixText: r'$ '),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<int>(
          initialValue: _selectedMethodId,
          decoration: const InputDecoration(labelText: 'Payout method'),
          items: [
            for (final m in widget.payoutMethods) DropdownMenuItem(value: m.id, child: Text(m.displayName)),
          ],
          onChanged: (v) => setState(() => _selectedMethodId = v),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: widget.onAddMethod,
          icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
          label: const Text('Add a new payout method'),
        ),
        const SizedBox(height: 16),
        AppButton(label: 'Submit withdrawal request', onPressed: _submit, isLoading: _busy),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Add a payout method', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'banking', label: Text('Bank')),
            ButtonSegment(value: 'bkash', label: Text('bKash')),
            ButtonSegment(value: 'nagad', label: Text('Nagad')),
          ],
          selected: {_methodType},
          onSelectionChanged: (s) => setState(() => _methodType = s.first),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _holderController,
          decoration: const InputDecoration(labelText: 'Account holder name'),
        ),
        const SizedBox(height: 12),
        if (_methodType == 'banking') ...[
          TextField(controller: _bankNameController, decoration: const InputDecoration(labelText: 'Bank name')),
          const SizedBox(height: 12),
          TextField(
              controller: _accountNumberController, decoration: const InputDecoration(labelText: 'Account number')),
          const SizedBox(height: 12),
          TextField(controller: _swiftController, decoration: const InputDecoration(labelText: 'SWIFT code (optional)')),
          const SizedBox(height: 12),
          TextField(
              controller: _routingController,
              decoration: const InputDecoration(labelText: 'Branch / routing number (optional)')),
          const SizedBox(height: 12),
          TextField(controller: _bankCityController, decoration: const InputDecoration(labelText: 'Bank city (optional)')),
          const SizedBox(height: 12),
          TextField(controller: _countryController, decoration: const InputDecoration(labelText: 'Country (optional)')),
        ] else ...[
          TextField(
            controller: _mobileController,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(labelText: '${_methodType == 'bkash' ? 'bKash' : 'Nagad'} number'),
          ),
        ],
        const SizedBox(height: 20),
        Row(
          children: [
            if (widget.canCancel) ...[
              Expanded(child: AppOutlinedButton(label: 'Cancel', onPressed: widget.onCancel)),
              const SizedBox(width: 12),
            ],
            Expanded(child: AppButton(label: 'Save method', onPressed: _submit, isLoading: _busy)),
          ],
        ),
      ],
    );
  }
}
