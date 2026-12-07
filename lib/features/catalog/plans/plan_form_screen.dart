import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/theme/ua_tokens.dart';
import '../../../core/widgets/widgets.dart';
import 'plan_repository.dart';

/// Create/edit form for a subscription plan. Pass [planId] to edit an
/// existing plan; omit it to create a new one.
///
/// Only the fields accepted by the backend's `store`/`update` validation are
/// editable here (name, slug, prices, seat/label/release limits, and the
/// role auto-assigned on purchase). `features`, `distribution_enabled` and
/// `analytics_enabled` are exposed by the API for display but aren't part of
/// either request's validated payload, so they're shown read-only when
/// editing an existing plan rather than offered as form fields.
class PlanFormScreen extends ConsumerStatefulWidget {
  final int? planId;

  const PlanFormScreen({super.key, this.planId});

  @override
  ConsumerState<PlanFormScreen> createState() => _PlanFormScreenState();
}

class _PlanFormScreenState extends ConsumerState<PlanFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _slugController = TextEditingController();
  final _monthlyPriceController = TextEditingController();
  final _yearlyPriceController = TextEditingController();
  final _maxLabelsController = TextEditingController(text: '0');
  final _maxArtistsController = TextEditingController(text: '0');
  final _maxReleasesController = TextEditingController(text: '0');
  final _maxUsersController = TextEditingController(text: '0');
  String? _assignRoleOnPurchase;
  bool _loading = false;
  bool _initialLoading = false;
  Object? _loadError;
  List<String> _features = const [];
  bool _distributionEnabled = false;
  bool _analyticsEnabled = false;

  bool get _isEditing => widget.planId != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _load();
    } else {
      _nameController.addListener(_syncSlug);
    }
  }

  void _syncSlug() {
    final slug = _nameController.text
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'(^-+)|(-+$)'), '');
    _slugController.text = slug;
  }

  Future<void> _load() async {
    setState(() {
      _initialLoading = true;
      _loadError = null;
    });
    try {
      final plan = await ref.read(planRepositoryProvider).show(widget.planId!);
      _nameController.text = plan.name;
      _slugController.text = plan.slug;
      _monthlyPriceController.text = plan.monthlyPrice?.toString() ?? '';
      _yearlyPriceController.text = plan.yearlyPrice?.toString() ?? '';
      _maxLabelsController.text = plan.maxLabels.toString();
      _maxArtistsController.text = plan.maxArtists.toString();
      _maxReleasesController.text = plan.maxReleases.toString();
      _maxUsersController.text = plan.maxUsers.toString();
      _assignRoleOnPurchase = plan.assignRoleOnPurchase;
      _features = plan.features;
      _distributionEnabled = plan.distributionEnabled;
      _analyticsEnabled = plan.analyticsEnabled;
      if (mounted) setState(() => _initialLoading = false);
    } catch (e) {
      if (mounted) {
        setState(() {
          _loadError = e;
          _initialLoading = false;
        });
      }
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _loading = true);
    try {
      final params = (
        name: _nameController.text.trim(),
        slug: _slugController.text.trim(),
        monthlyPrice: double.tryParse(_monthlyPriceController.text.trim()),
        yearlyPrice: double.tryParse(_yearlyPriceController.text.trim()),
        maxLabels: int.tryParse(_maxLabelsController.text) ?? 0,
        maxArtists: int.tryParse(_maxArtistsController.text) ?? 0,
        maxReleases: int.tryParse(_maxReleasesController.text) ?? 0,
        maxUsers: int.tryParse(_maxUsersController.text) ?? 0,
        assignRoleOnPurchase: _assignRoleOnPurchase,
      );

      if (_isEditing) {
        await ref.read(planRepositoryProvider).update(
              widget.planId!,
              name: params.name,
              slug: params.slug,
              monthlyPrice: params.monthlyPrice,
              yearlyPrice: params.yearlyPrice,
              maxLabels: params.maxLabels,
              maxArtists: params.maxArtists,
              maxReleases: params.maxReleases,
              maxUsers: params.maxUsers,
              assignRoleOnPurchase: params.assignRoleOnPurchase,
            );
      } else {
        await ref.read(planRepositoryProvider).create(
              name: params.name,
              slug: params.slug,
              monthlyPrice: params.monthlyPrice,
              yearlyPrice: params.yearlyPrice,
              maxLabels: params.maxLabels,
              maxArtists: params.maxArtists,
              maxReleases: params.maxReleases,
              maxUsers: params.maxUsers,
              assignRoleOnPurchase: params.assignRoleOnPurchase,
            );
      }
      if (mounted) {
        showAppSnackBar(context, _isEditing ? 'Plan updated.' : 'Plan created.');
        Navigator.of(context).pop();
      }
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit plan' : 'New plan')),
      body: _initialLoading
          ? const LoadingState()
          : _loadError != null
              ? ErrorState(message: "Couldn't load plan. Try again.", onRetry: _load)
              : AbsorbPointer(
                  absorbing: _loading,
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
                      children: [
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(labelText: 'Name'),
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                        ),
                        SizedBox(height: tokens.spaceMd),
                        TextFormField(
                          controller: _slugController,
                          decoration: const InputDecoration(labelText: 'Slug'),
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                        ),
                        SizedBox(height: tokens.spaceMd),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _monthlyPriceController,
                                decoration: const InputDecoration(labelText: 'Monthly price'),
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              ),
                            ),
                            SizedBox(width: tokens.spaceMd),
                            Expanded(
                              child: TextFormField(
                                controller: _yearlyPriceController,
                                decoration: const InputDecoration(labelText: 'Yearly price'),
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: tokens.spaceMd),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _maxLabelsController,
                                decoration: const InputDecoration(labelText: 'Max labels'),
                                keyboardType: TextInputType.number,
                                validator: (v) => (int.tryParse(v ?? '') ?? -1) < 0 ? 'Required' : null,
                              ),
                            ),
                            SizedBox(width: tokens.spaceMd),
                            Expanded(
                              child: TextFormField(
                                controller: _maxArtistsController,
                                decoration: const InputDecoration(labelText: 'Max artists'),
                                keyboardType: TextInputType.number,
                                validator: (v) => (int.tryParse(v ?? '') ?? -1) < 0 ? 'Required' : null,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: tokens.spaceMd),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _maxReleasesController,
                                decoration: const InputDecoration(labelText: 'Max releases'),
                                keyboardType: TextInputType.number,
                                validator: (v) => (int.tryParse(v ?? '') ?? -1) < 0 ? 'Required' : null,
                              ),
                            ),
                            SizedBox(width: tokens.spaceMd),
                            Expanded(
                              child: TextFormField(
                                controller: _maxUsersController,
                                decoration: const InputDecoration(labelText: 'Max users'),
                                keyboardType: TextInputType.number,
                                validator: (v) => (int.tryParse(v ?? '') ?? -1) < 0 ? 'Required' : null,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: tokens.spaceMd),
                        DropdownButtonFormField<String?>(
                          initialValue: _assignRoleOnPurchase,
                          decoration: const InputDecoration(labelText: 'Assign role on purchase'),
                          items: const [
                            DropdownMenuItem(value: null, child: Text('None')),
                            DropdownMenuItem(value: 'artist', child: Text('Artist')),
                            DropdownMenuItem(value: 'label', child: Text('Label')),
                          ],
                          onChanged: (v) => setState(() => _assignRoleOnPurchase = v),
                        ),
                        if (_isEditing) ...[
                          SizedBox(height: tokens.spaceLg),
                          Text('Other plan attributes', style: Theme.of(context).textTheme.titleSmall),
                          SizedBox(height: tokens.spaceXs),
                          Text(
                            'Not editable from this app — managed elsewhere.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          SizedBox(height: tokens.spaceSm),
                          Wrap(
                            spacing: tokens.spaceSm,
                            children: [
                              StatusBadge(status: _distributionEnabled ? 'active' : 'inactive', label: 'Distribution'),
                              StatusBadge(status: _analyticsEnabled ? 'active' : 'inactive', label: 'Analytics'),
                              if (_features.isNotEmpty)
                                for (final f in _features) StatusBadge(status: 'info', label: f),
                            ],
                          ),
                        ],
                        SizedBox(height: tokens.spaceLg),
                        UAButton.primary(label: 'Save', onPressed: _save, isLoading: _loading),
                      ],
                    ),
                  ),
                ),
    );
  }
}
