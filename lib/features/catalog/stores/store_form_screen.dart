import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/theme/ua_spacing.dart';
import '../../../core/theme/ua_tokens.dart';
import '../../../core/widgets/widgets.dart';
import 'store_repository.dart';

/// Create/edit form for a distribution store. Pass [storeId] to edit an
/// existing store (fetched on load); omit it to create a new one.
class StoreFormScreen extends ConsumerStatefulWidget {
  final String? storeId;

  const StoreFormScreen({super.key, this.storeId});

  @override
  ConsumerState<StoreFormScreen> createState() => _StoreFormScreenState();
}

class _StoreFormScreenState extends ConsumerState<StoreFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _goLiveDaysController = TextEditingController(text: '0');
  bool _supportsDownload = false;
  bool _supportsStreaming = false;
  bool _active = true;
  String? _existingLogoUrl;
  String? _newLogoPath;
  bool _loading = false;
  bool _initialLoading = false;
  Object? _loadError;

  bool get _isEditing => widget.storeId != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) _load();
  }

  Future<void> _load() async {
    setState(() {
      _initialLoading = true;
      _loadError = null;
    });
    try {
      final store = await ref.read(storeRepositoryProvider).show(widget.storeId!);
      _nameController.text = store.name;
      _descriptionController.text = store.description ?? '';
      _goLiveDaysController.text = (store.goLiveDays ?? 0).toString();
      _supportsDownload = store.supportsDownload;
      _supportsStreaming = store.supportsStreaming;
      _active = store.active;
      _existingLogoUrl = store.logoUrl;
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

  Future<void> _pickLogo() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked != null) setState(() => _newLogoPath = picked.path);
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _loading = true);
    try {
      if (_isEditing) {
        await ref.read(storeRepositoryProvider).update(
              widget.storeId!,
              name: _nameController.text.trim(),
              description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
              supportsDownload: _supportsDownload,
              supportsStreaming: _supportsStreaming,
              active: _active,
              goLiveDays: int.tryParse(_goLiveDaysController.text) ?? 0,
              logoPath: _newLogoPath,
            );
      } else {
        await ref.read(storeRepositoryProvider).create(
              name: _nameController.text.trim(),
              description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
              supportsDownload: _supportsDownload,
              supportsStreaming: _supportsStreaming,
              active: _active,
              goLiveDays: int.tryParse(_goLiveDaysController.text) ?? 0,
              logoPath: _newLogoPath,
            );
      }
      if (mounted) {
        showAppSnackBar(context, _isEditing ? 'Store updated.' : 'Store created.');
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
      appBar: AppBar(title: Text(_isEditing ? 'Edit store' : 'New store')),
      body: _initialLoading
          ? const LoadingState()
          : _loadError != null
              ? ErrorState(message: "Couldn't load store. Try again.", onRetry: _load)
              : AbsorbPointer(
                  absorbing: _loading,
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
                      children: [
                        Center(
                          child: GestureDetector(
                            onTap: _pickLogo,
                            child: UAPhoto(
                              semanticLabel: 'Store logo',
                              filePath: _newLogoPath,
                              networkUrl: _newLogoPath == null ? _existingLogoUrl : null,
                              width: tokens.spaceXxxl,
                              height: tokens.spaceXxxl,
                              radius: UARadius.pill,
                              grain: false,
                              fallbackIcon: LucideIcons.imagePlus,
                            ),
                          ),
                        ),
                        SizedBox(height: tokens.spaceXs),
                        Center(
                          child: TextButton(onPressed: _pickLogo, child: const Text('Change logo')),
                        ),
                        SizedBox(height: tokens.spaceMd),
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(labelText: 'Name'),
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                        ),
                        SizedBox(height: tokens.spaceMd),
                        TextFormField(
                          controller: _descriptionController,
                          decoration: const InputDecoration(labelText: 'Description'),
                          maxLines: 3,
                        ),
                        SizedBox(height: tokens.spaceMd),
                        TextFormField(
                          controller: _goLiveDaysController,
                          decoration: const InputDecoration(labelText: 'Go-live days'),
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            final n = int.tryParse(v ?? '');
                            if (n == null || n < 0) return 'Enter a valid number';
                            return null;
                          },
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Supports download'),
                          value: _supportsDownload,
                          onChanged: (v) => setState(() => _supportsDownload = v),
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Supports streaming'),
                          value: _supportsStreaming,
                          onChanged: (v) => setState(() => _supportsStreaming = v),
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Active'),
                          value: _active,
                          onChanged: (v) => setState(() => _active = v),
                        ),
                        SizedBox(height: tokens.spaceBase),
                        UAButton.primary(label: 'Save', onPressed: _save, isLoading: _loading),
                      ],
                    ),
                  ),
                ),
    );
  }
}
