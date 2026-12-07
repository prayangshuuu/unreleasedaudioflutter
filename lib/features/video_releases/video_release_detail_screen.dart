import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/api/api_exception.dart';
import '../../core/auth/auth_provider.dart';
import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/widgets/widgets.dart';
import '../artists/artist_repository.dart';
import 'video_release_model.dart';
import 'video_release_repository.dart';

const _kVideoTypes = <String, String>{
  'official_music_video': 'Official music video',
  'lyric_video': 'Lyric video',
  'visualizer': 'Visualizer',
  'live_performance': 'Live performance',
  'behind_the_scenes': 'Behind the scenes',
  'other': 'Other',
};

const _kArtistRoles = <String, String>{'primary': 'Primary', 'featured': 'Featured', 'director': 'Director'};

const _kStatuses = <String>[
  'draft',
  'submitted',
  'under_review',
  'processing',
  'approved',
  'live',
  'rejected',
  'sent_to_vevo',
];

class VideoReleaseDetailScreen extends ConsumerStatefulWidget {
  final String releaseId;

  const VideoReleaseDetailScreen({super.key, required this.releaseId});

  @override
  ConsumerState<VideoReleaseDetailScreen> createState() => _VideoReleaseDetailScreenState();
}

class _VideoReleaseDetailScreenState extends ConsumerState<VideoReleaseDetailScreen> {
  bool _busy = false;

  void _refresh() => ref.invalidate(videoReleaseDetailProvider(widget.releaseId));

  Future<void> _run(Future<void> Function() action, {String? successMessage}) async {
    setState(() => _busy = true);
    try {
      await action();
      _refresh();
      if (successMessage != null && mounted) showAppSnackBar(context, successMessage);
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _editInfoTab(VideoReleaseModel release) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => _InfoTabDialog(release: release),
    );
    if (result == null) return;
    await _run(() => ref.read(videoReleaseRepositoryProvider).updateTab(widget.releaseId, 'info', result), successMessage: 'Saved.');
  }

  Future<void> _editCreditsTab(VideoReleaseModel release) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => _CreditsTabDialog(release: release),
    );
    if (result == null) return;
    await _run(() => ref.read(videoReleaseRepositoryProvider).updateTab(widget.releaseId, 'credits', result), successMessage: 'Saved.');
  }

  Future<void> _editRightsTab(VideoReleaseModel release) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => _RightsTabDialog(release: release),
    );
    if (result == null) return;
    await _run(() => ref.read(videoReleaseRepositoryProvider).updateTab(widget.releaseId, 'rights', result), successMessage: 'Saved.');
  }

  Future<void> _addArtist() async {
    final result = await showDialog<Map<String, String>>(context: context, builder: (_) => const _AddArtistDialog());
    if (result == null) return;
    await _run(
      () => ref.read(videoReleaseRepositoryProvider).storeArtist(widget.releaseId, artistId: result['artist_id']!, role: result['role']!),
      successMessage: 'Artist added.',
    );
  }

  Future<void> _removeArtist(VideoReleaseArtistCredit credit) async {
    if (credit.artistId == null) return;
    final confirmed = await confirmDialog(
      context,
      title: 'Remove artist',
      message: 'Remove ${credit.name} (${credit.role}) from this release?',
      confirmLabel: 'Remove',
    );
    if (!confirmed) return;
    await _run(
      () => ref.read(videoReleaseRepositoryProvider).destroyArtist(widget.releaseId, credit.artistId!),
      successMessage: 'Artist removed.',
    );
  }

  Future<void> _uploadVideo() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['mp4', 'mov']);
    final path = result?.files.single.path;
    if (path == null) return;
    await _run(
      () => ref.read(videoReleaseRepositoryProvider).storeAssets(widget.releaseId, videoPath: path),
      successMessage: 'Video uploaded.',
    );
  }

  Future<void> _uploadThumbnail() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 95);
    if (picked == null) return;
    await _run(
      () => ref.read(videoReleaseRepositoryProvider).storeAssets(widget.releaseId, thumbnailPath: picked.path),
      successMessage: 'Thumbnail uploaded.',
    );
  }

  Future<void> _uploadSubtitle() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['srt', 'vtt']);
    final path = result?.files.single.path;
    if (path == null) return;
    await _run(
      () => ref.read(videoReleaseRepositoryProvider).storeAssets(widget.releaseId, subtitlePath: path),
      successMessage: 'Subtitle uploaded.',
    );
  }

  Future<void> _submit() async {
    final confirmed = await confirmDialog(
      context,
      title: 'Submit for review',
      message: 'Submit this video release for review? You won\'t be able to make further changes until it\'s reviewed.',
      confirmLabel: 'Submit',
      isDestructive: false,
    );
    if (!confirmed) return;
    await _run(() => ref.read(videoReleaseRepositoryProvider).submit(widget.releaseId), successMessage: 'Submitted for review.');
  }

  Future<void> _delete() async {
    final confirmed = await confirmDialog(
      context,
      title: 'Delete video release',
      message: 'This permanently deletes the video release and its uploaded media.',
      confirmLabel: 'Delete',
    );
    if (!confirmed) return;

    setState(() => _busy = true);
    try {
      await ref.read(videoReleaseRepositoryProvider).delete(widget.releaseId);
      if (mounted) {
        showAppSnackBar(context, 'Video release deleted.');
        Navigator.of(context).pop(true);
      }
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _updateStatus(VideoReleaseModel release) async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => _StatusDialog(currentStatus: release.status),
    );
    if (result == null) return;
    await _run(
      () => ref.read(videoReleaseRepositoryProvider).updateStatus(
            widget.releaseId,
            result['status']!,
            rejectionReason: result['rejection_reason'],
          ),
      successMessage: 'Status updated.',
    );
  }

  Future<void> _editAdminFields(VideoReleaseModel release) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => _AdminFieldsDialog(release: release),
    );
    if (result == null) return;
    await _run(
      () => ref.read(videoReleaseRepositoryProvider).updateAdminFields(widget.releaseId, result),
      successMessage: 'Admin fields updated.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = ref.watch(authProviderUserOrThrow).isAdmin;
    final releaseAsync = ref.watch(videoReleaseDetailProvider(widget.releaseId));
    final tokens = context.ua;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Video release'),
        actions: [
          IconButton(
            tooltip: 'Delete video release',
            icon: const Icon(LucideIcons.trash2, size: UAIconSize.md),
            onPressed: _busy ? null : _delete,
          ),
        ],
      ),
      body: AbsorbPointer(
        absorbing: _busy,
        child: AsyncValueView(
          value: releaseAsync,
          onRetry: _refresh,
          data: (release) {
            final video = release.video;
            return ListView(
              padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
              children: [
                Row(
                  children: [
                    Expanded(child: Text(release.title, style: Theme.of(context).textTheme.titleLarge)),
                    SizedBox(width: tokens.spaceSm),
                    StatusBadge(status: release.status),
                  ],
                ),
                if (video != null) ...[
                  SizedBox(height: tokens.spaceMd),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(tokens.radiusSm),
                    child: LinearProgressIndicator(value: video.completionPercentage / 100),
                  ),
                  SizedBox(height: tokens.spaceXs),
                  Text('${video.completionPercentage}% complete', style: Theme.of(context).textTheme.bodySmall),
                ],
                SizedBox(height: tokens.spaceBase),
                SectionCard(
                  title: 'Overview',
                  child: Column(
                    children: [
                      LabeledValue(label: 'Label', value: release.label ?? '—'),
                      LabeledValue(label: 'Genre', value: release.genre ?? '—'),
                      LabeledValue(label: 'Release date', value: release.releaseDate ?? '—'),
                    ],
                  ),
                ),
                SizedBox(height: tokens.spaceBase),
                SectionCard(
                  title: 'Artists',
                  trailing: IconButton(
                    tooltip: 'Add artist',
                    icon: const Icon(LucideIcons.userPlus, size: UAIconSize.md),
                    onPressed: _busy ? null : _addArtist,
                  ),
                  child: release.artists.isEmpty
                      ? const Text('No artists credited yet.')
                      : Column(
                          children: [
                            for (final credit in release.artists)
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(credit.name),
                                subtitle: Text(_kArtistRoles[credit.role] ?? credit.role ?? ''),
                                trailing: IconButton(
                                  tooltip: 'Remove artist',
                                  icon: const Icon(LucideIcons.x, size: UAIconSize.sm),
                                  onPressed: _busy ? null : () => _removeArtist(credit),
                                ),
                              ),
                          ],
                        ),
                ),
                SizedBox(height: tokens.spaceBase),
                SectionCard(
                  title: 'Release info',
                  trailing: IconButton(
                    tooltip: 'Edit release info',
                    icon: const Icon(LucideIcons.pencil, size: UAIconSize.md),
                    onPressed: _busy ? null : () => _editInfoTab(release),
                  ),
                  child: LabeledValue(label: 'Video type', value: _kVideoTypes[video?.videoType] ?? video?.videoType ?? 'Not set'),
                ),
                SizedBox(height: tokens.spaceBase),
                SectionCard(
                  title: 'Song & credits',
                  trailing: IconButton(
                    tooltip: 'Edit song and credits',
                    icon: const Icon(LucideIcons.pencil, size: UAIconSize.md),
                    onPressed: _busy ? null : () => _editCreditsTab(release),
                  ),
                  child: Column(
                    children: [
                      LabeledValue(label: 'Song title', value: video?.songTitle ?? '—'),
                      LabeledValue(label: 'ISRC', value: video?.isrc ?? '—'),
                      LabeledValue(label: 'UPC', value: video?.upc ?? '—'),
                      LabeledValue(label: 'Record label', value: video?.recordLabel ?? '—'),
                      LabeledValue(label: 'Publisher', value: video?.publisher ?? '—'),
                      LabeledValue(label: 'Release year', value: video?.releaseYear?.toString() ?? '—'),
                      LabeledValue(label: 'P-line owner', value: video?.pLineOwner ?? '—'),
                      LabeledValue(label: 'C-line owner', value: video?.cLineOwner ?? '—'),
                      const Divider(),
                      LabeledValue(label: 'Singer', value: video?.credits.singer ?? '—'),
                      LabeledValue(label: 'Composer', value: video?.credits.composer ?? '—'),
                      LabeledValue(label: 'Lyricist', value: video?.credits.lyricist ?? '—'),
                      LabeledValue(label: 'Music producer', value: video?.credits.musicProducer ?? '—'),
                      LabeledValue(label: 'Video director', value: video?.credits.videoDirector ?? '—'),
                      LabeledValue(label: 'Editor', value: video?.credits.editor ?? '—'),
                      LabeledValue(label: 'Cinematographer', value: video?.credits.cinematographer ?? '—'),
                      LabeledValue(label: 'Production company', value: video?.credits.productionCompany ?? '—'),
                    ],
                  ),
                ),
                SizedBox(height: tokens.spaceBase),
                SectionCard(
                  title: 'Rights & distribution',
                  trailing: IconButton(
                    tooltip: 'Edit rights and distribution',
                    icon: const Icon(LucideIcons.pencil, size: UAIconSize.md),
                    onPressed: _busy ? null : () => _editRightsTab(release),
                  ),
                  child: Column(
                    children: [
                      LabeledValue(label: 'Audio rights owner', value: video?.rights.audioRightsOwner ?? '—'),
                      LabeledValue(label: 'Video rights owner', value: video?.rights.videoRightsOwner ?? '—'),
                      LabeledValue(label: 'Rights confirmed', value: video?.rights.rightsConfirmed == true ? 'Yes' : 'No'),
                      LabeledValue(label: 'Content ID enabled', value: video?.rights.contentIdEnabled == true ? 'Yes' : 'No'),
                      LabeledValue(label: 'Territory', value: video?.rights.territoryType ?? '—'),
                      const Divider(),
                      LabeledValue(label: 'VEVO', value: video?.distribution.vevo == true ? 'Enabled' : 'Off'),
                      LabeledValue(label: 'YouTube Music', value: video?.distribution.youtubeMusic == true ? 'Enabled' : 'Off'),
                      LabeledValue(label: 'Apple Music', value: video?.distribution.appleMusic == true ? 'Enabled' : 'Off'),
                      LabeledValue(label: 'Tidal', value: video?.distribution.tidal == true ? 'Enabled' : 'Off'),
                    ],
                  ),
                ),
                SizedBox(height: tokens.spaceBase),
                SectionCard(
                  title: 'Assets',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (video?.thumbnailUrl != null) ...[
                        UAPhoto(
                          networkUrl: video!.thumbnailUrl,
                          semanticLabel: '${release.title} thumbnail',
                          height: 140,
                          width: double.infinity,
                          radius: tokens.radiusMd,
                          fallbackIcon: LucideIcons.film,
                        ),
                        SizedBox(height: tokens.spaceMd),
                      ],
                      LabeledValue(label: 'Video', value: video?.videoUrl != null ? 'Uploaded (${video?.videoFormat ?? ''})' : 'Not uploaded'),
                      LabeledValue(label: 'Subtitle', value: video?.subtitleUrl != null ? 'Uploaded' : 'Not uploaded'),
                      SizedBox(height: tokens.spaceMd),
                      Wrap(
                        spacing: tokens.spaceSm,
                        runSpacing: tokens.spaceSm,
                        children: [
                          UAButton.ghost(
                            expand: false,
                            onPressed: _busy ? null : _uploadVideo,
                            icon: LucideIcons.video,
                            label: 'Upload video',
                          ),
                          UAButton.ghost(
                            expand: false,
                            onPressed: _busy ? null : _uploadThumbnail,
                            icon: LucideIcons.image,
                            label: 'Upload thumbnail',
                          ),
                          UAButton.ghost(
                            expand: false,
                            onPressed: _busy ? null : _uploadSubtitle,
                            icon: LucideIcons.captions,
                            label: 'Upload subtitle',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (isAdmin) ...[
                  SizedBox(height: tokens.spaceBase),
                  SectionCard(
                    title: 'Status',
                    trailing: TextButton(onPressed: _busy ? null : () => _updateStatus(release), child: const Text('Update')),
                    child: StatusBadge(status: release.status),
                  ),
                  SizedBox(height: tokens.spaceBase),
                  SectionCard(
                    title: 'Admin fields',
                    trailing: IconButton(
                      tooltip: 'Edit admin fields',
                      icon: const Icon(LucideIcons.pencil, size: UAIconSize.md),
                      onPressed: _busy ? null : () => _editAdminFields(release),
                    ),
                    child: Column(
                      children: [
                        LabeledValue(label: 'VEVO live URL', value: video?.admin.vevoLiveUrl ?? '—'),
                        LabeledValue(label: 'YouTube video URL', value: video?.admin.youtubeVideoUrl ?? '—'),
                        LabeledValue(label: 'Admin notes', value: video?.admin.adminNotes ?? '—'),
                        LabeledValue(label: 'Rejection reason', value: video?.admin.rejectionReason ?? '—'),
                      ],
                    ),
                  ),
                ],
                if (release.isDraft) ...[
                  SizedBox(height: tokens.spaceLg),
                  UAButton.primary(label: 'Submit for review', icon: LucideIcons.send, onPressed: _busy ? null : _submit),
                ],
                SizedBox(height: tokens.spaceLg),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _InfoTabDialog extends StatefulWidget {
  final VideoReleaseModel release;

  const _InfoTabDialog({required this.release});

  @override
  State<_InfoTabDialog> createState() => _InfoTabDialogState();
}

class _InfoTabDialogState extends State<_InfoTabDialog> {
  late final TextEditingController _title;
  late final TextEditingController _primaryGenreId;
  late final TextEditingController _secondaryGenreId;
  late final TextEditingController _languageId;
  late String _videoType;
  DateTime? _releaseDate;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.release.title);
    _primaryGenreId = TextEditingController();
    _secondaryGenreId = TextEditingController();
    _languageId = TextEditingController();
    _videoType = widget.release.video?.videoType ?? 'official_music_video';
    _releaseDate = DateTime.tryParse(widget.release.releaseDate ?? '');
  }

  @override
  void dispose() {
    _title.dispose();
    _primaryGenreId.dispose();
    _secondaryGenreId.dispose();
    _languageId.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit release info'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: _title, decoration: const InputDecoration(labelText: 'Title')),
            SizedBox(height: context.ua.spaceMd),
            DropdownButtonFormField<String>(
              initialValue: _videoType,
              decoration: const InputDecoration(labelText: 'Video type'),
              items: [for (final e in _kVideoTypes.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
              onChanged: (v) => setState(() => _videoType = v ?? _videoType),
            ),
            SizedBox(height: context.ua.spaceMd),
            TextField(
              controller: _primaryGenreId,
              decoration: const InputDecoration(labelText: 'Primary genre ID'),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: context.ua.spaceMd),
            TextField(
              controller: _secondaryGenreId,
              decoration: const InputDecoration(labelText: 'Secondary genre ID'),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: context.ua.spaceMd),
            TextField(
              controller: _languageId,
              decoration: const InputDecoration(labelText: 'Language ID'),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: context.ua.spaceMd),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(_releaseDate == null ? 'Release date' : '${_releaseDate!.toLocal()}'.split(' ').first),
              trailing: const Icon(LucideIcons.calendar, size: UAIconSize.md),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _releaseDate ?? DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2100),
                );
                if (picked != null) setState(() => _releaseDate = picked);
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () {
            if (_title.text.trim().isEmpty || _releaseDate == null) {
              showAppSnackBar(context, 'Title and release date are required.', isError: true);
              return;
            }
            Navigator.pop(context, <String, dynamic>{
              'title': _title.text.trim(),
              'video_type': _videoType,
              'release_date': _releaseDate!.toIso8601String().split('T').first,
              if (_primaryGenreId.text.trim().isNotEmpty) 'primary_genre_id': _primaryGenreId.text.trim(),
              if (_secondaryGenreId.text.trim().isNotEmpty) 'secondary_genre_id': _secondaryGenreId.text.trim(),
              if (_languageId.text.trim().isNotEmpty) 'language_id': _languageId.text.trim(),
            });
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _CreditsTabDialog extends StatefulWidget {
  final VideoReleaseModel release;

  const _CreditsTabDialog({required this.release});

  @override
  State<_CreditsTabDialog> createState() => _CreditsTabDialogState();
}

class _CreditsTabDialogState extends State<_CreditsTabDialog> {
  late final Map<String, TextEditingController> _c;

  @override
  void initState() {
    super.initState();
    final v = widget.release.video;
    _c = {
      'song_title': TextEditingController(text: v?.songTitle),
      'isrc': TextEditingController(text: v?.isrc),
      'upc': TextEditingController(text: v?.upc),
      'record_label': TextEditingController(text: v?.recordLabel),
      'publisher': TextEditingController(text: v?.publisher),
      'release_year': TextEditingController(text: v?.releaseYear?.toString()),
      'p_line_owner': TextEditingController(text: v?.pLineOwner),
      'c_line_owner': TextEditingController(text: v?.cLineOwner),
      'credit_singer': TextEditingController(text: v?.credits.singer),
      'credit_composer': TextEditingController(text: v?.credits.composer),
      'credit_lyricist': TextEditingController(text: v?.credits.lyricist),
      'credit_music_producer': TextEditingController(text: v?.credits.musicProducer),
      'credit_video_director': TextEditingController(text: v?.credits.videoDirector),
      'credit_editor': TextEditingController(text: v?.credits.editor),
      'credit_cinematographer': TextEditingController(text: v?.credits.cinematographer),
      'credit_production_company': TextEditingController(text: v?.credits.productionCompany),
    };
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  static const _required = [
    'song_title', 'record_label', 'release_year', 'p_line_owner', 'c_line_owner',
    'credit_singer', 'credit_composer', 'credit_lyricist', 'credit_video_director',
  ];

  static const _labels = {
    'song_title': 'Song title *',
    'isrc': 'ISRC',
    'upc': 'UPC',
    'record_label': 'Record label *',
    'publisher': 'Publisher',
    'release_year': 'Release year *',
    'p_line_owner': 'P-line owner *',
    'c_line_owner': 'C-line owner *',
    'credit_singer': 'Singer *',
    'credit_composer': 'Composer *',
    'credit_lyricist': 'Lyricist *',
    'credit_music_producer': 'Music producer',
    'credit_video_director': 'Video director *',
    'credit_editor': 'Editor',
    'credit_cinematographer': 'Cinematographer',
    'credit_production_company': 'Production company',
  };

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit song & credits'),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final key in _labels.keys) ...[
                TextField(
                  controller: _c[key],
                  decoration: InputDecoration(labelText: _labels[key]),
                  keyboardType: key == 'release_year' ? TextInputType.number : TextInputType.text,
                ),
                SizedBox(height: context.ua.spaceSm),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () {
            for (final key in _required) {
              if (_c[key]!.text.trim().isEmpty) {
                showAppSnackBar(context, 'Fill in every required (*) field.', isError: true);
                return;
              }
            }
            final result = <String, dynamic>{};
            for (final entry in _c.entries) {
              if (entry.value.text.trim().isNotEmpty) result[entry.key] = entry.value.text.trim();
            }
            Navigator.pop(context, result);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _RightsTabDialog extends StatefulWidget {
  final VideoReleaseModel release;

  const _RightsTabDialog({required this.release});

  @override
  State<_RightsTabDialog> createState() => _RightsTabDialogState();
}

class _RightsTabDialogState extends State<_RightsTabDialog> {
  late final TextEditingController _audioRightsOwner;
  late final TextEditingController _videoRightsOwner;
  late final TextEditingController _customCountries;
  late bool _rightsConfirmed;
  late bool _contentIdEnabled;
  late String _territoryType;
  late bool _vevo;
  late bool _youtubeMusic;
  late bool _appleMusic;
  late bool _tidal;

  @override
  void initState() {
    super.initState();
    final r = widget.release.video?.rights;
    final d = widget.release.video?.distribution;
    _audioRightsOwner = TextEditingController(text: r?.audioRightsOwner);
    _videoRightsOwner = TextEditingController(text: r?.videoRightsOwner);
    _customCountries = TextEditingController(text: r?.customCountries.join(', '));
    _rightsConfirmed = r?.rightsConfirmed ?? false;
    _contentIdEnabled = r?.contentIdEnabled ?? false;
    _territoryType = r?.territoryType ?? 'worldwide';
    _vevo = d?.vevo ?? false;
    _youtubeMusic = d?.youtubeMusic ?? false;
    _appleMusic = d?.appleMusic ?? false;
    _tidal = d?.tidal ?? false;
  }

  @override
  void dispose() {
    _audioRightsOwner.dispose();
    _videoRightsOwner.dispose();
    _customCountries.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit rights & distribution'),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: _audioRightsOwner, decoration: const InputDecoration(labelText: 'Audio rights owner *')),
              SizedBox(height: context.ua.spaceSm),
              TextField(controller: _videoRightsOwner, decoration: const InputDecoration(labelText: 'Video rights owner *')),
              SizedBox(height: context.ua.spaceSm),
              DropdownButtonFormField<String>(
                initialValue: _territoryType,
                decoration: const InputDecoration(labelText: 'Territory'),
                items: const [
                  DropdownMenuItem(value: 'worldwide', child: Text('Worldwide')),
                  DropdownMenuItem(value: 'custom', child: Text('Custom countries')),
                ],
                onChanged: (v) => setState(() => _territoryType = v ?? 'worldwide'),
              ),
              if (_territoryType == 'custom') ...[
                SizedBox(height: context.ua.spaceSm),
                TextField(
                  controller: _customCountries,
                  decoration: const InputDecoration(labelText: 'Country IDs (comma-separated) *'),
                ),
              ],
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('I confirm I own or control all rights to this content *'),
                value: _rightsConfirmed,
                onChanged: (v) => setState(() => _rightsConfirmed = v ?? false),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Content ID enabled'),
                value: _contentIdEnabled,
                onChanged: (v) => setState(() => _contentIdEnabled = v),
              ),
              const Divider(),
              SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('VEVO'), value: _vevo, onChanged: (v) => setState(() => _vevo = v)),
              SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('YouTube Music'), value: _youtubeMusic, onChanged: (v) => setState(() => _youtubeMusic = v)),
              SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Apple Music'), value: _appleMusic, onChanged: (v) => setState(() => _appleMusic = v)),
              SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Tidal'), value: _tidal, onChanged: (v) => setState(() => _tidal = v)),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () {
            if (_audioRightsOwner.text.trim().isEmpty || _videoRightsOwner.text.trim().isEmpty) {
              showAppSnackBar(context, 'Rights owner fields are required.', isError: true);
              return;
            }
            if (!_rightsConfirmed) {
              showAppSnackBar(context, 'You must confirm rights ownership.', isError: true);
              return;
            }
            if (_territoryType == 'custom' && _customCountries.text.trim().isEmpty) {
              showAppSnackBar(context, 'Provide at least one country ID for custom territory.', isError: true);
              return;
            }
            Navigator.pop(context, <String, dynamic>{
              'audio_rights_owner': _audioRightsOwner.text.trim(),
              'video_rights_owner': _videoRightsOwner.text.trim(),
              'rights_confirmed': _rightsConfirmed,
              'content_id_enabled': _contentIdEnabled,
              'territory_type': _territoryType,
              if (_territoryType == 'custom')
                'custom_countries': _customCountries.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
              'dist_vevo': _vevo,
              'dist_youtube_music': _youtubeMusic,
              'dist_apple_music': _appleMusic,
              'dist_tidal': _tidal,
            });
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _AddArtistDialog extends ConsumerStatefulWidget {
  const _AddArtistDialog();

  @override
  ConsumerState<_AddArtistDialog> createState() => _AddArtistDialogState();
}

class _AddArtistDialogState extends ConsumerState<_AddArtistDialog> {
  String? _artistId;
  String _role = 'primary';

  @override
  Widget build(BuildContext context) {
    final artistsAsync = ref.watch(artistOptionsProvider);

    return AlertDialog(
      title: const Text('Add artist credit'),
      content: SizedBox(
        width: double.maxFinite,
        child: artistsAsync.when(
          data: (artists) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _artistId,
                decoration: const InputDecoration(labelText: 'Artist'),
                items: [for (final a in artists) DropdownMenuItem(value: a.id, child: Text(a.displayName))],
                onChanged: (v) => setState(() => _artistId = v),
              ),
              SizedBox(height: context.ua.spaceMd),
              DropdownButtonFormField<String>(
                initialValue: _role,
                decoration: const InputDecoration(labelText: 'Role'),
                items: [for (final e in _kArtistRoles.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
                onChanged: (v) => setState(() => _role = v ?? 'primary'),
              ),
            ],
          ),
          loading: () => Padding(padding: EdgeInsets.all(context.ua.spaceBase), child: const LoadingState()),
          error: (e, s) => const Text('Could not load artists.'),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: _artistId == null ? null : () => Navigator.pop(context, {'artist_id': _artistId!, 'role': _role}),
          child: const Text('Add'),
        ),
      ],
    );
  }
}

class _StatusDialog extends StatefulWidget {
  final String currentStatus;

  const _StatusDialog({required this.currentStatus});

  @override
  State<_StatusDialog> createState() => _StatusDialogState();
}

class _StatusDialogState extends State<_StatusDialog> {
  late String _status;
  final _reason = TextEditingController();

  @override
  void initState() {
    super.initState();
    _status = widget.currentStatus;
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Update status'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<String>(
            initialValue: _status,
            decoration: const InputDecoration(labelText: 'Status'),
            items: [for (final s in _kStatuses) DropdownMenuItem(value: s, child: Text(s.replaceAll('_', ' ')))],
            onChanged: (v) => setState(() => _status = v ?? _status),
          ),
          if (_status == 'rejected') ...[
            SizedBox(height: context.ua.spaceMd),
            TextField(controller: _reason, decoration: const InputDecoration(labelText: 'Rejection reason *'), maxLines: 3),
          ],
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () {
            if (_status == 'rejected' && _reason.text.trim().isEmpty) {
              showAppSnackBar(context, 'Add a rejection reason.', isError: true);
              return;
            }
            Navigator.pop(context, {'status': _status, if (_reason.text.trim().isNotEmpty) 'rejection_reason': _reason.text.trim()});
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _AdminFieldsDialog extends StatefulWidget {
  final VideoReleaseModel release;

  const _AdminFieldsDialog({required this.release});

  @override
  State<_AdminFieldsDialog> createState() => _AdminFieldsDialogState();
}

class _AdminFieldsDialogState extends State<_AdminFieldsDialog> {
  late final TextEditingController _vevoUrl;
  late final TextEditingController _youtubeUrl;
  late final TextEditingController _notes;

  @override
  void initState() {
    super.initState();
    final a = widget.release.video?.admin;
    _vevoUrl = TextEditingController(text: a?.vevoLiveUrl);
    _youtubeUrl = TextEditingController(text: a?.youtubeVideoUrl);
    _notes = TextEditingController(text: a?.adminNotes);
  }

  @override
  void dispose() {
    _vevoUrl.dispose();
    _youtubeUrl.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit admin fields'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: _vevoUrl, decoration: const InputDecoration(labelText: 'VEVO live URL')),
            SizedBox(height: context.ua.spaceMd),
            TextField(controller: _youtubeUrl, decoration: const InputDecoration(labelText: 'YouTube video URL')),
            SizedBox(height: context.ua.spaceMd),
            TextField(controller: _notes, decoration: const InputDecoration(labelText: 'Admin notes'), maxLines: 3),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () => Navigator.pop(context, <String, dynamic>{
            'vevo_live_url': _vevoUrl.text.trim().isEmpty ? null : _vevoUrl.text.trim(),
            'youtube_video_url': _youtubeUrl.text.trim().isEmpty ? null : _youtubeUrl.text.trim(),
            'admin_notes': _notes.text.trim().isEmpty ? null : _notes.text.trim(),
          }),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
