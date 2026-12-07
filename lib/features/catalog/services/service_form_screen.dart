import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/theme/ua_spacing.dart';
import '../../../core/theme/ua_tokens.dart';
import '../../../core/widgets/widgets.dart';
import 'service_repository.dart';

/// Create/edit form for a landing-page service. Pass [serviceId] to edit an
/// existing service (fetched on load); omit it to create a new one.
class ServiceFormScreen extends ConsumerStatefulWidget {
  final int? serviceId;

  const ServiceFormScreen({super.key, this.serviceId});

  @override
  ConsumerState<ServiceFormScreen> createState() => _ServiceFormScreenState();
}

class _ServiceFormScreenState extends ConsumerState<ServiceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isActive = true;
  String? _existingIconUrl;
  String? _newIconPath;
  bool _loading = false;
  bool _initialLoading = false;
  Object? _loadError;

  bool get _isEditing => widget.serviceId != null;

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
      final service = await ref.read(serviceRepositoryProvider).show(widget.serviceId!);
      _titleController.text = service.title;
      _descriptionController.text = service.description;
      _isActive = service.isActive;
      _existingIconUrl = service.iconUrl;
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

  Future<void> _pickIcon() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked != null) setState(() => _newIconPath = picked.path);
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _loading = true);
    try {
      if (_isEditing) {
        await ref.read(serviceRepositoryProvider).update(
              widget.serviceId!,
              title: _titleController.text.trim(),
              description: _descriptionController.text.trim(),
              isActive: _isActive,
              iconPath: _newIconPath,
            );
      } else {
        await ref.read(serviceRepositoryProvider).create(
              title: _titleController.text.trim(),
              description: _descriptionController.text.trim(),
              isActive: _isActive,
              iconPath: _newIconPath,
            );
      }
      if (mounted) {
        showAppSnackBar(context, _isEditing ? 'Service updated.' : 'Service created.');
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
      appBar: AppBar(title: Text(_isEditing ? 'Edit service' : 'New service')),
      body: _initialLoading
          ? const LoadingState()
          : _loadError != null
              ? ErrorState(message: "Couldn't load service. Try again.", onRetry: _load)
              : AbsorbPointer(
                  absorbing: _loading,
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
                      children: [
                        Center(
                          child: GestureDetector(
                            onTap: _pickIcon,
                            child: UAPhoto(
                              semanticLabel: 'Service icon',
                              filePath: _newIconPath,
                              networkUrl: _newIconPath == null ? _existingIconUrl : null,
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
                          child: TextButton(onPressed: _pickIcon, child: const Text('Change icon')),
                        ),
                        SizedBox(height: tokens.spaceMd),
                        TextFormField(
                          controller: _titleController,
                          decoration: const InputDecoration(labelText: 'Title'),
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                        ),
                        SizedBox(height: tokens.spaceMd),
                        TextFormField(
                          controller: _descriptionController,
                          decoration: const InputDecoration(labelText: 'Description'),
                          maxLines: 4,
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Active'),
                          value: _isActive,
                          onChanged: (v) => setState(() => _isActive = v),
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
