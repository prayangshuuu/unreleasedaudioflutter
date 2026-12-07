import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/widgets/widgets.dart';
import '../releases/catalog_lookup.dart';
import 'track_models.dart';
import 'track_repository.dart';

class _FormLookupData {
  final TrackModel? track;
  final List<LookupItem> artists;
  final List<CreditRoleLookup> creditRoles;

  _FormLookupData({this.track, required this.artists, required this.creditRoles});
}

final _trackFormDataProvider = FutureProvider.autoDispose.family<_FormLookupData, String?>((ref, trackId) async {
  final trackRepo = ref.watch(trackRepositoryProvider);
  final catalogRepo = ref.watch(catalogLookupRepositoryProvider);

  final results = await Future.wait([
    trackId != null ? trackRepo.show(trackId) : Future<TrackModel?>.value(null),
    catalogRepo.artists(),
    catalogRepo.creditRoles(),
  ]);

  return _FormLookupData(
    track: results[0] as TrackModel?,
    artists: results[1] as List<LookupItem>,
    creditRoles: results[2] as List<CreditRoleLookup>,
  );
});

/// Handles both "add a track to a release" (`releaseId` set) and "edit an
/// existing track" (`trackId` set). `UpdateTrackRequest`/`StoreTrackRequest`
/// both require `copyright_holder`/`copyright_year`/`track_artists`/`credits`
/// even though `TrackResource` doesn't return the first two or `credits` at
/// all, so on edit those always start blank/default — see the form body.
class TrackFormScreen extends ConsumerWidget {
  final String? releaseId;
  final String? trackId;

  const TrackFormScreen({super.key, this.releaseId, this.trackId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEdit = trackId != null;
    final dataAsync = ref.watch(_trackFormDataProvider(trackId));

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Track' : 'Add Track')),
      body: AsyncValueView(
        value: dataAsync,
        onRetry: () => ref.invalidate(_trackFormDataProvider(trackId)),
        data: (data) => _TrackForm(releaseId: releaseId, trackId: trackId, initial: data),
      ),
    );
  }
}

class _TrackForm extends ConsumerStatefulWidget {
  final String? releaseId;
  final String? trackId;
  final _FormLookupData initial;

  const _TrackForm({required this.releaseId, required this.trackId, required this.initial});

  @override
  ConsumerState<_TrackForm> createState() => _TrackFormState();
}

class _TrackFormState extends ConsumerState<_TrackForm> {
  final _formKey = GlobalKey<FormState>();
  late final _titleController = TextEditingController(text: widget.initial.track?.title ?? '');
  late final _mixVersionController = TextEditingController(text: widget.initial.track?.mixVersion ?? '');
  late final _isrcController = TextEditingController(text: widget.initial.track?.isrc ?? '');
  late final _copyrightHolderController = TextEditingController();
  late final _copyrightYearController = TextEditingController(text: DateTime.now().year.toString());
  late final _lyricsController = TextEditingController();

  bool _explicit = false;
  bool _hasLicense = false;
  String? _audioPath;
  final List<TrackArtistInput> _trackArtists = [];
  final List<TrackCreditInput> _credits = [];
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final track = widget.initial.track;
    _explicit = track?.explicit ?? false;
    if (track != null) {
      for (final a in track.artists) {
        _trackArtists.add(TrackArtistInput(artistId: a.artistId, artistName: a.name, role: a.role.toLowerCase()));
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _mixVersionController.dispose();
    _isrcController.dispose();
    _copyrightHolderController.dispose();
    _copyrightYearController.dispose();
    _lyricsController.dispose();
    super.dispose();
  }

  Future<void> _pickAudio() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['wav', 'mp3']);
    if (result != null && result.files.single.path != null) {
      setState(() => _audioPath = result.files.single.path);
    }
  }

  Future<void> _pickArtist() async {
    final selected = await showModalBottomSheet<LookupItem>(
      context: context,
      builder: (context) => ListView(
        children: widget.initial.artists.map((a) => ListTile(title: Text(a.name), onTap: () => Navigator.pop(context, a))).toList(),
      ),
    );
    if (selected != null) {
      setState(() => _trackArtists.add(TrackArtistInput(artistId: selected.id, artistName: selected.name)));
    }
  }

  Future<void> _pickCreditRole() async {
    final selected = await showModalBottomSheet<CreditRoleLookup>(
      context: context,
      builder: (context) => ListView(
        children: widget.initial.creditRoles.map((r) => ListTile(title: Text(r.label), onTap: () => Navigator.pop(context, r))).toList(),
      ),
    );
    if (selected != null) {
      setState(() => _credits.add(TrackCreditInput(creditRoleId: selected.id, creditRoleLabel: selected.label)));
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (widget.trackId == null && _audioPath == null) {
      showAppSnackBar(context, 'Pick an audio file (WAV or MP3).', isError: true);
      return;
    }
    if (_trackArtists.isEmpty || !_trackArtists.any((a) => a.role == 'primary')) {
      showAppSnackBar(context, 'Add at least one artist with the "primary" role.', isError: true);
      return;
    }
    if (_credits.isEmpty) {
      showAppSnackBar(context, 'Add at least one credit (e.g. a composer).', isError: true);
      return;
    }

    setState(() => _busy = true);
    try {
      final repo = ref.read(trackRepositoryProvider);
      final copyrightYear = int.tryParse(_copyrightYearController.text.trim()) ?? DateTime.now().year;

      if (widget.trackId == null) {
        final track = await repo.create(
          widget.releaseId!,
          title: _titleController.text.trim(),
          mixVersion: _mixVersionController.text.trim(),
          copyrightHolder: _copyrightHolderController.text.trim(),
          copyrightYear: copyrightYear,
          isrc: _isrcController.text.trim(),
          explicit: _explicit,
          lyrics: _lyricsController.text.trim(),
          audioPath: _audioPath!,
          trackArtists: _trackArtists,
          credits: _credits,
        );
        if (!mounted) return;
        showAppSnackBar(context, 'Track added.');
        context.pop(track);
      } else {
        final track = await repo.update(
          widget.trackId!,
          title: _titleController.text.trim(),
          mixVersion: _mixVersionController.text.trim(),
          copyrightHolder: _copyrightHolderController.text.trim(),
          copyrightYear: copyrightYear,
          isrc: _isrcController.text.trim(),
          explicit: _explicit,
          hasLicense: _hasLicense,
          lyrics: _lyricsController.text.trim(),
          audioPath: _audioPath,
          trackArtists: _trackArtists,
          credits: _credits,
        );
        if (!mounted) return;
        showAppSnackBar(context, 'Track updated.');
        context.pop(track);
      }
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.fieldError('credits') ?? e.fieldError('track_artists') ?? e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.trackId != null;
    final tokens = context.ua;

    return AbsorbPointer(
      absorbing: _busy,
      child: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Title is required' : null,
            ),
            SizedBox(height: tokens.spaceMd),
            TextFormField(
              controller: _mixVersionController,
              decoration: const InputDecoration(labelText: 'Mix version (optional)'),
            ),
            SizedBox(height: tokens.spaceMd),
            TextFormField(
              controller: _copyrightHolderController,
              decoration: const InputDecoration(labelText: 'Copyright holder (℗ line)'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            SizedBox(height: tokens.spaceMd),
            TextFormField(
              controller: _copyrightYearController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Copyright year'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            SizedBox(height: tokens.spaceMd),
            TextFormField(
              controller: _isrcController,
              decoration: const InputDecoration(labelText: 'ISRC (optional, 12 chars)'),
            ),
            SizedBox(height: tokens.spaceMd),
            TextFormField(
              controller: _lyricsController,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Lyrics (optional)'),
            ),
            SizedBox(height: tokens.spaceSm),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Explicit content'),
              value: _explicit,
              onChanged: (v) => setState(() => _explicit = v),
            ),
            if (isEdit)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Has license documents'),
                value: _hasLicense,
                onChanged: (v) => setState(() => _hasLicense = v),
              ),
            Divider(height: tokens.spaceLg),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(isEdit ? 'Replace audio (optional)' : 'Audio file'),
              subtitle: Text(_audioPath?.split('/').last ?? 'None selected'),
              trailing: const Icon(LucideIcons.upload, size: UAIconSize.md),
              onTap: _pickAudio,
            ),
            Divider(height: tokens.spaceLg),
            Text('Artists', style: Theme.of(context).textTheme.titleSmall),
            SizedBox(height: tokens.spaceXs),
            Text(
              'At least one artist with the "primary" role is required.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: tokens.mutedInk),
            ),
            ..._trackArtists.asMap().entries.map((entry) {
              final i = entry.key;
              final row = entry.value;
              return Card(
                child: ListTile(
                  title: Text(row.artistName),
                  subtitle: DropdownButton<String>(
                    value: row.role,
                    isExpanded: true,
                    items: trackArtistRoles.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                    onChanged: (v) => setState(() => row.role = v ?? row.role),
                  ),
                  trailing: IconButton(
                    tooltip: 'Remove artist',
                    icon: const Icon(LucideIcons.x, size: UAIconSize.md),
                    onPressed: () => setState(() => _trackArtists.removeAt(i)),
                  ),
                ),
              );
            }),
            UAButton.ghost(label: 'Add artist', icon: LucideIcons.userPlus, onPressed: _pickArtist),
            Divider(height: tokens.spaceLg),
            Text('Credits', style: Theme.of(context).textTheme.titleSmall),
            SizedBox(height: tokens.spaceXs),
            Text(
              'At least one credit (e.g. a composer) is required.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: tokens.mutedInk),
            ),
            ..._credits.asMap().entries.map((entry) {
              final i = entry.key;
              final row = entry.value;
              return Card(
                child: ListTile(
                  title: Text(row.creditRoleLabel),
                  subtitle: TextFormField(
                    initialValue: row.contributorName,
                    decoration: const InputDecoration(labelText: 'Contributor name'),
                    onChanged: (v) => row.contributorName = v,
                  ),
                  trailing: IconButton(
                    tooltip: 'Remove credit',
                    icon: const Icon(LucideIcons.x, size: UAIconSize.md),
                    onPressed: () => setState(() => _credits.removeAt(i)),
                  ),
                ),
              );
            }),
            UAButton.ghost(label: 'Add credit', icon: LucideIcons.plus, onPressed: _pickCreditRole),
            SizedBox(height: tokens.spaceLg),
            UAButton.primary(label: isEdit ? 'Save track' : 'Add track', isLoading: _busy, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
