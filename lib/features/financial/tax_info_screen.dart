import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import 'models/tax_information.dart';
import 'repositories/billing_repository.dart';

const _kFormTypes = ['W-9', 'W-8BEN', 'W-8BEN-E'];

/// `Routes.taxInfo` — submit/update the authenticated customer's tax
/// information (`GET/POST /profile/billing/tax`).
class TaxInfoScreen extends ConsumerStatefulWidget {
  const TaxInfoScreen({super.key});

  @override
  ConsumerState<TaxInfoScreen> createState() => _TaxInfoScreenState();
}

class _TaxInfoScreenState extends ConsumerState<TaxInfoScreen> {
  String _formType = 'W-9';
  final _legalNameController = TextEditingController();
  final _entityTypeController = TextEditingController();
  final _tinController = TextEditingController();
  final _address1Controller = TextEditingController();
  final _address2Controller = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _postalController = TextEditingController();
  final _countryController = TextEditingController();
  final _signatureController = TextEditingController();
  bool _treatyBenefits = false;
  String? _documentPath;
  String? _documentName;
  bool _initialized = false;
  bool _saving = false;

  @override
  void dispose() {
    _legalNameController.dispose();
    _entityTypeController.dispose();
    _tinController.dispose();
    _address1Controller.dispose();
    _address2Controller.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _postalController.dispose();
    _countryController.dispose();
    _signatureController.dispose();
    super.dispose();
  }

  void _prefill(TaxInformation? info) {
    if (_initialized || info == null) return;
    _formType = info.formType;
    _legalNameController.text = info.legalName;
    _entityTypeController.text = info.entityType ?? '';
    _address1Controller.text = info.addressLine1;
    _address2Controller.text = info.addressLine2 ?? '';
    _cityController.text = info.city;
    _stateController.text = info.state ?? '';
    _postalController.text = info.postalCode ?? '';
    _countryController.text = info.country;
    _treatyBenefits = info.treatyBenefitsClaimed;
    _initialized = true;
  }

  Future<void> _pickDocument() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);
    final file = result?.files.single;
    if (file?.path == null) return;
    setState(() {
      _documentPath = file!.path;
      _documentName = file.name;
    });
  }

  Future<void> _submit() async {
    if (_legalNameController.text.trim().isEmpty ||
        _tinController.text.trim().isEmpty ||
        _address1Controller.text.trim().isEmpty ||
        _cityController.text.trim().isEmpty ||
        _countryController.text.trim().isEmpty ||
        _signatureController.text.trim().isEmpty) {
      showAppSnackBar(context, 'Fill in all required fields and sign the form.', isError: true);
      return;
    }

    setState(() => _saving = true);
    try {
      await ref.read(billingRepositoryProvider).submitTaxInformation(
            formType: _formType,
            legalName: _legalNameController.text.trim(),
            entityType: _entityTypeController.text.trim().isEmpty ? null : _entityTypeController.text.trim(),
            tinEncrypted: _tinController.text.trim(),
            addressLine1: _address1Controller.text.trim(),
            addressLine2: _address2Controller.text.trim().isEmpty ? null : _address2Controller.text.trim(),
            city: _cityController.text.trim(),
            state: _stateController.text.trim().isEmpty ? null : _stateController.text.trim(),
            postalCode: _postalController.text.trim().isEmpty ? null : _postalController.text.trim(),
            country: _countryController.text.trim(),
            treatyBenefitsClaimed: _treatyBenefits,
            digitalSignature: _signatureController.text.trim(),
            documentFilePath: _documentPath,
          );
      if (mounted) showAppSnackBar(context, 'Tax information submitted for verification.');
      ref.invalidate(taxInformationProvider);
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final taxAsync = ref.watch(taxInformationProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Tax information')),
      body: AsyncValueView(
        value: taxAsync,
        onRetry: () => ref.invalidate(taxInformationProvider),
        data: (info) {
          _prefill(info);
          final locked = info?.isVerified ?? false;
          final tokens = context.ua;

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (info != null)
                  SectionCard(
                    child: Row(
                      children: [
                        Expanded(child: Text('Status', style: Theme.of(context).textTheme.titleSmall)),
                        StatusBadge(status: info.status),
                      ],
                    ),
                  ),
                if (info != null) SizedBox(height: tokens.spaceBase),
                if (locked)
                  Padding(
                    padding: EdgeInsets.only(bottom: tokens.spaceBase),
                    child: const Text('Your tax information is verified. Contact support to make changes.'),
                  ),
                AbsorbPointer(
                  absorbing: locked,
                  child: Opacity(
                    opacity: locked ? 0.5 : 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DropdownButtonFormField<String>(
                          initialValue: _formType,
                          decoration: const InputDecoration(labelText: 'Form type'),
                          items: [for (final t in _kFormTypes) DropdownMenuItem(value: t, child: Text(t))],
                          onChanged: (v) => setState(() => _formType = v ?? _formType),
                        ),
                        SizedBox(height: tokens.spaceMd),
                        TextField(controller: _legalNameController, decoration: const InputDecoration(labelText: 'Legal name *')),
                        SizedBox(height: tokens.spaceMd),
                        TextField(controller: _entityTypeController, decoration: const InputDecoration(labelText: 'Entity type (optional)')),
                        SizedBox(height: tokens.spaceMd),
                        TextField(
                          controller: _tinController,
                          decoration: const InputDecoration(labelText: 'Tax ID / SSN / EIN *'),
                          obscureText: true,
                        ),
                        SizedBox(height: tokens.spaceMd),
                        TextField(controller: _address1Controller, decoration: const InputDecoration(labelText: 'Address line 1 *')),
                        SizedBox(height: tokens.spaceMd),
                        TextField(controller: _address2Controller, decoration: const InputDecoration(labelText: 'Address line 2 (optional)')),
                        SizedBox(height: tokens.spaceMd),
                        TextField(controller: _cityController, decoration: const InputDecoration(labelText: 'City *')),
                        SizedBox(height: tokens.spaceMd),
                        TextField(controller: _stateController, decoration: const InputDecoration(labelText: 'State (optional)')),
                        SizedBox(height: tokens.spaceMd),
                        TextField(controller: _postalController, decoration: const InputDecoration(labelText: 'Postal code (optional)')),
                        SizedBox(height: tokens.spaceMd),
                        TextField(controller: _countryController, decoration: const InputDecoration(labelText: 'Country *')),
                        SizedBox(height: tokens.spaceSm),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          value: _treatyBenefits,
                          title: const Text('Claiming tax treaty benefits'),
                          onChanged: (v) => setState(() => _treatyBenefits = v ?? false),
                        ),
                        SizedBox(height: tokens.spaceSm),
                        UAButton.ghost(
                          expand: false,
                          onPressed: _pickDocument,
                          icon: LucideIcons.paperclip,
                          label: _documentName ?? (info?.hasDocument == true ? 'Replace document (PDF)' : 'Attach document (PDF, optional)'),
                        ),
                        SizedBox(height: tokens.spaceMd),
                        TextField(
                          controller: _signatureController,
                          decoration: const InputDecoration(labelText: 'Digital signature (type your full legal name) *'),
                        ),
                        if (info?.verifiedAt != null) ...[
                          SizedBox(height: tokens.spaceMd),
                          Text('Verified ${AppFormatters.date(info!.verifiedAt)}',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: tokens.mutedInk)),
                        ],
                      ],
                    ),
                  ),
                ),
                SizedBox(height: tokens.spaceLg),
                if (!locked) UAButton.primary(label: 'Submit tax information', onPressed: _submit, isLoading: _saving),
              ],
            ),
          );
        },
      ),
    );
  }
}
