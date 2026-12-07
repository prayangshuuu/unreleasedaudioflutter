import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/widgets/widgets.dart';
import '../artists/artist_repository.dart';
import '../labels/label_repository.dart';
import 'video_release_repository.dart';

const _kReleaseTypes = <String, String>{'single': 'Single', 'album': 'Album', 'ep': 'EP'};

/// Admin-only creation of a new video release (`POST /video-releases`).
/// `label_id`/`artist_id` are backed by real pickers since Labels and
/// Artists are both in this app's scope; `created_by` (the owning user) and
/// genre/language IDs have no lookup endpoint in scope, so they're entered
/// as raw numeric IDs.
class VideoReleaseFormScreen extends ConsumerStatefulWidget {
  const VideoReleaseFormScreen({super.key});

  @override
  ConsumerState<VideoReleaseFormScreen> createState() => _VideoReleaseFormScreenState();
}

class _VideoReleaseFormScreenState extends ConsumerState<VideoReleaseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _createdBy = TextEditingController();
  final _primaryGenreId = TextEditingController();
  final _secondaryGenreId = TextEditingController();
  final _languageId = TextEditingController();
  String _type = 'single';
  String? _labelId;
  String? _artistId;
  DateTime? _releaseDate;
  bool _previouslyReleased = false;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _createdBy.dispose();
    _primaryGenreId.dispose();
    _secondaryGenreId.dispose();
    _languageId.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _releaseDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _releaseDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_labelId == null) {
      showAppSnackBar(context, 'Pick a label.', isError: true);
      return;
    }

    setState(() => _saving = true);
    final fields = <String, dynamic>{
      'title': _title.text.trim(),
      'type': _type,
      'created_by': _createdBy.text.trim(),
      'label_id': _labelId,
      if (_artistId != null) 'artist_id': _artistId,
      if (_releaseDate != null) 'release_date': _releaseDate!.toIso8601String().split('T').first,
      if (_languageId.text.trim().isNotEmpty) 'language_id': _languageId.text.trim(),
      if (_primaryGenreId.text.trim().isNotEmpty) 'primary_genre_id': _primaryGenreId.text.trim(),
      if (_secondaryGenreId.text.trim().isNotEmpty) 'secondary_genre_id': _secondaryGenreId.text.trim(),
      'previously_released': _previouslyReleased,
    };

    try {
      await ref.read(videoReleaseRepositoryProvider).adminCreate(fields);
      if (mounted) {
        showAppSnackBar(context, 'Video release created.');
        Navigator.of(context).pop(true);
      }
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final labelsAsync = ref.watch(labelOptionsProvider);
    final artistsAsync = ref.watch(artistOptionsProvider);
    final tokens = context.ua;

    return Scaffold(
      appBar: AppBar(title: const Text('New video release')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Title *'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Title is required.' : null,
            ),
            SizedBox(height: tokens.spaceMd),
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Type'),
              items: [for (final e in _kReleaseTypes.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
              onChanged: (v) => setState(() => _type = v ?? 'single'),
            ),
            SizedBox(height: tokens.spaceMd),
            TextFormField(
              controller: _createdBy,
              decoration: const InputDecoration(labelText: 'Owning user ID *', helperText: 'The customer this release belongs to.'),
              keyboardType: TextInputType.number,
              validator: (v) => (v == null || v.trim().isEmpty) ? 'An owning user ID is required.' : null,
            ),
            SizedBox(height: tokens.spaceMd),
            labelsAsync.when(
              data: (labels) => DropdownButtonFormField<String>(
                initialValue: _labelId,
                decoration: const InputDecoration(labelText: 'Label *'),
                items: [for (final l in labels) DropdownMenuItem(value: l.id, child: Text(l.name))],
                onChanged: (v) => setState(() => _labelId = v),
              ),
              loading: () => const LoadingState(),
              error: (e, s) => const Text('Could not load labels.'),
            ),
            SizedBox(height: tokens.spaceMd),
            artistsAsync.when(
              data: (artists) => DropdownButtonFormField<String>(
                initialValue: _artistId,
                decoration: const InputDecoration(labelText: 'Primary artist'),
                items: [for (final a in artists) DropdownMenuItem(value: a.id, child: Text(a.displayName))],
                onChanged: (v) => setState(() => _artistId = v),
              ),
              loading: () => const LoadingState(),
              error: (e, s) => const Text('Could not load artists.'),
            ),
            SizedBox(height: tokens.spaceMd),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(_releaseDate == null ? 'Release date' : '${_releaseDate!.toLocal()}'.split(' ').first),
              trailing: const Icon(LucideIcons.calendar, size: UAIconSize.md),
              onTap: _pickDate,
            ),
            SizedBox(height: tokens.spaceSm),
            TextFormField(
              controller: _languageId,
              decoration: const InputDecoration(labelText: 'Language ID'),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: tokens.spaceMd),
            TextFormField(
              controller: _primaryGenreId,
              decoration: const InputDecoration(labelText: 'Primary genre ID'),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: tokens.spaceMd),
            TextFormField(
              controller: _secondaryGenreId,
              decoration: const InputDecoration(labelText: 'Secondary genre ID'),
              keyboardType: TextInputType.number,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Previously released'),
              value: _previouslyReleased,
              onChanged: (v) => setState(() => _previouslyReleased = v),
            ),
            SizedBox(height: tokens.spaceLg),
            UAButton.primary(label: 'Create video release', isLoading: _saving, onPressed: _save),
          ],
        ),
      ),
    );
  }
}
