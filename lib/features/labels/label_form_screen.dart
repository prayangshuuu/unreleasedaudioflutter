import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/api/api_exception.dart';
import '../../core/auth/auth_provider.dart';
import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/widgets/widgets.dart';
import 'label_model.dart';
import 'label_repository.dart';

/// Create/edit form for a label. Pass [label] to edit an existing one; omit
/// it to create a new one.
///
/// Admins must assign an owner when creating a label (the API requires
/// `owner_id` unless the caller self-owns, which only applies to customer
/// accounts); since there's no user-directory endpoint in this app's scope,
/// admins enter the target user's numeric ID directly.
class LabelFormScreen extends ConsumerStatefulWidget {
  final LabelModel? label;

  const LabelFormScreen({super.key, this.label});

  @override
  ConsumerState<LabelFormScreen> createState() => _LabelFormScreenState();
}

class _LabelFormScreenState extends ConsumerState<LabelFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _slug;
  late final TextEditingController _ownerId;
  bool _featuredOnLanding = false;
  bool _saving = false;
  String? _pickedImagePath;

  bool get _isEditing => widget.label != null;

  @override
  void initState() {
    super.initState();
    final l = widget.label;
    _name = TextEditingController(text: l?.name ?? '');
    _slug = TextEditingController(text: l?.slug ?? '');
    _ownerId = TextEditingController(text: l?.owner?.id.toString() ?? '');
    _featuredOnLanding = l?.featuredOnLanding ?? false;
  }

  @override
  void dispose() {
    _name.dispose();
    _slug.dispose();
    _ownerId.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked != null) setState(() => _pickedImagePath = picked.path);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final isAdmin = ref.read(authProviderUserOrThrow).isAdmin;
    final fields = <String, dynamic>{
      'name': _name.text.trim(),
      if (_slug.text.trim().isNotEmpty) 'slug': _slug.text.trim(),
    };
    if (isAdmin) {
      fields['owner_id'] = _ownerId.text.trim();
      fields['featured_on_landing'] = _featuredOnLanding;
    }

    try {
      if (_isEditing) {
        await ref.read(labelRepositoryProvider).update(widget.label!.id, fields, imagePath: _pickedImagePath);
      } else {
        await ref.read(labelRepositoryProvider).create(fields, imagePath: _pickedImagePath);
      }
      if (mounted) {
        showAppSnackBar(context, _isEditing ? 'Label updated.' : 'Label created.');
        Navigator.of(context).pop(true);
      }
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.fieldError('name') ?? e.fieldError('owner_id') ?? e.message, isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = ref.watch(authProviderUserOrThrow).isAdmin;
    final tokens = context.ua;

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit label' : 'New label')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
          children: [
            Center(
              child: GestureDetector(
                onTap: _pickImage,
                child: Stack(
                  children: [
                    if (_pickedImagePath != null || widget.label?.imageUrl != null)
                      UAPhoto(
                        filePath: _pickedImagePath,
                        networkUrl: _pickedImagePath == null ? widget.label?.imageUrl : null,
                        semanticLabel: 'Label logo',
                        width: 88,
                        height: 88,
                        radius: UARadius.pill,
                        grain: false,
                        fallbackIcon: LucideIcons.building2,
                      )
                    else
                      CircleAvatar(
                        radius: 44,
                        backgroundColor: tokens.coral20,
                        foregroundColor: tokens.jet,
                        child: const Icon(LucideIcons.building2, size: UAIconSize.lg),
                      ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: CircleAvatar(
                        radius: 15,
                        backgroundColor: tokens.coral,
                        foregroundColor: tokens.jet,
                        child: const Icon(LucideIcons.camera, size: UAIconSize.sm),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: tokens.spaceLg),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Name *'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Label name is required.' : null,
            ),
            SizedBox(height: tokens.spaceMd),
            TextFormField(
              controller: _slug,
              decoration: const InputDecoration(labelText: 'Slug', helperText: 'Leave blank to auto-generate from the name.'),
            ),
            if (isAdmin) ...[
              SizedBox(height: tokens.spaceLg),
              Text('Admin', style: Theme.of(context).textTheme.titleMedium),
              SizedBox(height: tokens.spaceSm),
              TextFormField(
                controller: _ownerId,
                decoration: const InputDecoration(labelText: 'Owner user ID *'),
                keyboardType: TextInputType.number,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'An owner user ID is required.' : null,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Featured on landing page'),
                value: _featuredOnLanding,
                onChanged: (v) => setState(() => _featuredOnLanding = v),
              ),
            ],
            SizedBox(height: tokens.spaceLg),
            UAButton.primary(label: _isEditing ? 'Save changes' : 'Create label', isLoading: _saving, onPressed: _save),
          ],
        ),
      ),
    );
  }
}
