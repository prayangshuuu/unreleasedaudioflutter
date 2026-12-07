import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/widgets/widgets.dart';
import 'smart_link_models.dart';
import 'smart_link_repository.dart';

/// Admin-only create/edit form. When editing, [existing] is passed via the
/// route's `extra` — the backend's smart-link `update` endpoint doesn't
/// accept `release_id`/`artist_id` changes (only `store` does), so those
/// fields are only shown when creating.
///
/// NOTE (judgment call): `POST /smartlinks` requires the release's *internal*
/// numeric `release_id` (`exists:releases,id`), but every release-listing
/// endpoint documented in REST_API.md (`GET /releases`) only ever exposes the
/// release's public UUID (`public_id`) via `ReleaseResource`. There is no API
/// response anywhere that surfaces the internal id, so a proper release
/// picker can't be built purely from what this app can see. This form takes
/// the internal release ID as a plain numeric field with an explanatory
/// hint, which keeps the feature usable without depending on another agent's
/// Releases module or guessing at IDs.
class SmartLinkFormScreen extends ConsumerStatefulWidget {
  final SmartLink? existing;

  const SmartLinkFormScreen({super.key, this.existing});

  @override
  ConsumerState<SmartLinkFormScreen> createState() => _SmartLinkFormScreenState();
}

class _SmartLinkFormScreenState extends ConsumerState<SmartLinkFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _slugController;
  late final TextEditingController _releaseIdController;
  late final TextEditingController _artistIdController;
  late String _status;
  DateTime? _releaseDate;
  late List<SmartLinkPlatformInput> _platforms;
  bool _submitting = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _slugController = TextEditingController(text: existing?.slug ?? '');
    _releaseIdController = TextEditingController(text: existing?.releaseId.toString() ?? '');
    _artistIdController = TextEditingController(text: existing?.artistId?.toString() ?? '');
    _status = existing?.status ?? 'active';
    _releaseDate = existing?.releaseDate;
    _platforms = existing != null && existing.platforms.isNotEmpty
        ? existing.platforms
            .map((p) => SmartLinkPlatformInput(name: p.platformName, url: p.url))
            .toList()
        : [SmartLinkPlatformInput()];
  }

  @override
  void dispose() {
    _titleController.dispose();
    _slugController.dispose();
    _releaseIdController.dispose();
    _artistIdController.dispose();
    super.dispose();
  }

  Future<void> _pickReleaseDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _releaseDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _releaseDate = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_platforms.every((p) => p.name.trim().isEmpty || p.url.trim().isEmpty)) {
      showAppSnackBar(context, 'Add at least one platform link.', isError: true);
      return;
    }

    final validPlatforms = _platforms.where((p) => p.name.trim().isNotEmpty && p.url.trim().isNotEmpty).toList();
    final releaseDateStr = _releaseDate != null
        ? '${_releaseDate!.year.toString().padLeft(4, '0')}-${_releaseDate!.month.toString().padLeft(2, '0')}-${_releaseDate!.day.toString().padLeft(2, '0')}'
        : null;

    setState(() => _submitting = true);
    try {
      final repo = ref.read(smartLinkRepositoryProvider);
      if (_isEditing) {
        await repo.update(
          widget.existing!.id,
          title: _titleController.text.trim(),
          slug: _slugController.text.trim(),
          status: _status,
          releaseDate: releaseDateStr,
          platforms: validPlatforms,
        );
      } else {
        final releaseId = int.tryParse(_releaseIdController.text.trim());
        if (releaseId == null) {
          if (mounted) showAppSnackBar(context, 'Release ID must be a number.', isError: true);
          setState(() => _submitting = false);
          return;
        }
        await repo.create(
          releaseId: releaseId,
          artistId: int.tryParse(_artistIdController.text.trim()),
          title: _titleController.text.trim(),
          slug: _slugController.text.trim(),
          status: _status,
          releaseDate: releaseDateStr,
          platforms: validPlatforms,
        );
      }
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit smart link' : 'New smart link')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Title is required.' : null,
            ),
            SizedBox(height: tokens.spaceBase),
            TextFormField(
              controller: _slugController,
              decoration: const InputDecoration(labelText: 'Slug', helperText: 'Used in the public URL /s/{slug}'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Slug is required.' : null,
            ),
            SizedBox(height: tokens.spaceBase),
            DropdownButtonFormField<String>(
              initialValue: _status,
              decoration: const InputDecoration(labelText: 'Status'),
              items: const [
                DropdownMenuItem(value: 'active', child: Text('Active')),
                DropdownMenuItem(value: 'inactive', child: Text('Inactive')),
              ],
              onChanged: (v) => setState(() => _status = v ?? _status),
            ),
            SizedBox(height: tokens.spaceBase),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Release date'),
              subtitle: Text(_releaseDate != null
                  ? '${_releaseDate!.year}-${_releaseDate!.month.toString().padLeft(2, '0')}-${_releaseDate!.day.toString().padLeft(2, '0')}'
                  : 'Not set'),
              trailing: const Icon(LucideIcons.calendar, size: UAIconSize.md),
              onTap: _pickReleaseDate,
            ),
            if (!_isEditing) ...[
              SizedBox(height: tokens.spaceBase),
              TextFormField(
                controller: _releaseIdController,
                decoration: const InputDecoration(
                  labelText: 'Release ID',
                  helperText: 'Numeric release ID.',
                ),
                keyboardType: TextInputType.number,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Release ID is required.' : null,
              ),
              SizedBox(height: tokens.spaceBase),
              TextFormField(
                controller: _artistIdController,
                decoration: const InputDecoration(labelText: 'Artist ID (optional)'),
                keyboardType: TextInputType.number,
              ),
            ],
            SizedBox(height: tokens.spaceLg),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Platform links', style: Theme.of(context).textTheme.titleMedium),
                TextButton.icon(
                  onPressed: () => setState(() => _platforms.add(SmartLinkPlatformInput())),
                  icon: const Icon(LucideIcons.plus, size: UAIconSize.sm),
                  label: const Text('Add'),
                ),
              ],
            ),
            for (int i = 0; i < _platforms.length; i++)
              Padding(
                padding: EdgeInsets.only(bottom: tokens.spaceSm),
                child: UACard(
                  padding: EdgeInsets.all(tokens.spaceMd),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            TextFormField(
                              initialValue: _platforms[i].name,
                              decoration: const InputDecoration(labelText: 'Platform name'),
                              onChanged: (v) => _platforms[i].name = v,
                            ),
                            SizedBox(height: tokens.spaceSm),
                            TextFormField(
                              initialValue: _platforms[i].url,
                              decoration: const InputDecoration(labelText: 'URL'),
                              keyboardType: TextInputType.url,
                              onChanged: (v) => _platforms[i].url = v,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove platform',
                        icon: const Icon(LucideIcons.circleMinus, size: UAIconSize.md),
                        onPressed: _platforms.length > 1
                            ? () => setState(() => _platforms.removeAt(i))
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            SizedBox(height: tokens.spaceBase),
            UAButton.primary(
              label: _isEditing ? 'Save changes' : 'Create smart link',
              isLoading: _submitting,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
