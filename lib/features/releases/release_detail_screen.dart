import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/api/api_exception.dart';
import '../../core/auth/auth_provider.dart';
import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import '../tracks/track_models.dart';
import '../tracks/track_repository.dart';
import 'catalog_lookup.dart';
import 'release_models.dart';
import 'release_repository.dart';

final _releaseDetailProvider = FutureProvider.autoDispose.family<ReleaseModel, String>((ref, id) {
  return ref.watch(releaseRepositoryProvider).show(id);
});

final _artistsLookupProvider = FutureProvider.autoDispose<List<LookupItem>>((ref) {
  return ref.watch(catalogLookupRepositoryProvider).artists();
});

const _tabTitles = ['Info', 'Tracks', 'Artists', 'Artwork', 'Checklist'];
const _adminTabTitle = 'Admin';

class ReleaseDetailScreen extends ConsumerStatefulWidget {
  final String releaseId;
  final String? initialTab;

  const ReleaseDetailScreen({super.key, required this.releaseId, this.initialTab});

  @override
  ConsumerState<ReleaseDetailScreen> createState() => _ReleaseDetailScreenState();
}

class _ReleaseDetailScreenState extends ConsumerState<ReleaseDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    final isAdmin = ref.read(authProviderUserOrThrow).isAdmin;
    final tabs = isAdmin ? [..._tabTitles, _adminTabTitle] : _tabTitles;
    final initialIndex = widget.initialTab != null ? tabs.indexOf(widget.initialTab!).clamp(0, tabs.length - 1) : 0;
    _tabController = TabController(length: tabs.length, vsync: this, initialIndex: initialIndex < 0 ? 0 : initialIndex);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _refresh() => ref.invalidate(_releaseDetailProvider(widget.releaseId));

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProviderUserOrThrow);
    final releaseAsync = ref.watch(_releaseDetailProvider(widget.releaseId));
    final tabs = user.isAdmin ? [..._tabTitles, _adminTabTitle] : _tabTitles;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Release'),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.pencil, size: UAIconSize.md),
            tooltip: 'Edit metadata',
            onPressed: () async {
              await context.push('/releases/${widget.releaseId}/edit');
              _refresh();
            },
          ),
        ],
        bottom: TabBar(controller: _tabController, isScrollable: true, tabs: tabs.map((t) => Tab(text: t)).toList()),
      ),
      body: AsyncValueView(
        value: releaseAsync,
        onRetry: _refresh,
        data: (release) => Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                context.ua.screenHorizontal,
                context.ua.spaceMd,
                context.ua.screenHorizontal,
                0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(release.title, style: Theme.of(context).textTheme.titleLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                  SizedBox(width: context.ua.spaceSm),
                  StatusBadge(status: release.status),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _InfoTab(release: release, onChanged: _refresh),
                  _TracksTab(release: release, onChanged: _refresh),
                  _ArtistsTab(releaseId: release.id),
                  _ArtworkTab(releaseId: release.id, artworkUrl: release.artworkUrl, onChanged: _refresh),
                  _ChecklistTab(releaseId: release.id),
                  if (user.isAdmin) _AdminTab(release: release, onChanged: _refresh),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Info tab ────────────────────────────────────────────────────────────

class _InfoTab extends ConsumerStatefulWidget {
  final ReleaseModel release;
  final VoidCallback onChanged;

  const _InfoTab({required this.release, required this.onChanged});

  @override
  ConsumerState<_InfoTab> createState() => _InfoTabState();
}

class _InfoTabState extends ConsumerState<_InfoTab> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action, {String? successMessage}) async {
    setState(() => _busy = true);
    try {
      await action();
      widget.onChanged();
      if (successMessage != null && mounted) showAppSnackBar(context, successMessage);
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submit() async {
    final confirmed = await confirmDialog(
      context,
      title: 'Submit release',
      message: 'Submit this release for admin review? Make sure tracks, artwork, artists, and the checklist are complete.',
      confirmLabel: 'Submit',
      isDestructive: false,
    );
    if (!confirmed) return;
    await _run(() => ref.read(releaseRepositoryProvider).submit(widget.release.id), successMessage: 'Release submitted.');
  }

  Future<void> _requestTakedown() async {
    final confirmed = await confirmDialog(
      context,
      title: 'Request takedown',
      message: 'Request that this release be taken down from stores?',
      confirmLabel: 'Request takedown',
    );
    if (!confirmed) return;
    await _run(() => ref.read(releaseRepositoryProvider).requestTakedown(widget.release.id), successMessage: 'Takedown requested.');
  }

  @override
  Widget build(BuildContext context) {
    final release = widget.release;
    final tokens = context.ua;
    return BusyOverlay(
      busy: _busy,
      child: ListView(
        padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
        children: [
          SectionCard(
            title: 'Details',
            child: Column(
              children: [
                LabeledValue(label: 'Type', value: release.displayType),
                LabeledValue(label: 'Status', valueWidget: StatusBadge(status: release.status)),
                LabeledValue(label: 'Label', value: release.label ?? '—'),
                LabeledValue(label: 'Genre', value: release.genre ?? '—'),
                LabeledValue(label: 'UPC', value: release.upc ?? '—'),
                LabeledValue(label: 'Release date', value: AppFormatters.date(release.releaseDate)),
                LabeledValue(label: 'Created', value: AppFormatters.date(release.createdAt)),
                LabeledValue(label: 'Tracks', value: '${release.tracks.length}'),
              ],
            ),
          ),
          SizedBox(height: tokens.spaceBase),
          if (release.status == 'draft')
            UAButton.primary(
              label: 'Submit for review',
              isLoading: _busy,
              onPressed: _submit,
              icon: LucideIcons.send,
            ),
          if (['approved', 'live', 'distributed'].contains(release.status)) ...[
            SizedBox(height: tokens.spaceSm),
            UAButton.ghost(
              label: 'Request takedown',
              isLoading: _busy,
              onPressed: _requestTakedown,
              icon: LucideIcons.circleMinus,
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Tracks tab ──────────────────────────────────────────────────────────

class _TracksTab extends ConsumerWidget {
  final ReleaseModel release;
  final VoidCallback onChanged;

  const _TracksTab({required this.release, required this.onChanged});

  Future<void> _deleteTrack(BuildContext context, WidgetRef ref, TrackModel track) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Delete track',
      message: 'Delete "${track.title}"? This cannot be undone.',
      confirmLabel: 'Delete',
    );
    if (!confirmed) return;
    try {
      await ref.read(trackRepositoryProvider).delete(track.id);
      onChanged();
      if (context.mounted) showAppSnackBar(context, 'Track deleted.');
    } on ApiException catch (e) {
      if (context.mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.ua;
    return Scaffold(
      body: release.tracks.isEmpty
          ? const EmptyState(
              icon: LucideIcons.music,
              title: 'No tracks yet.',
              subtitle: 'Add a track to get started.',
            )
          : ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
              itemCount: release.tracks.length,
              separatorBuilder: (_, _) => SizedBox(height: tokens.spaceSm),
              itemBuilder: (context, index) {
                final track = release.tracks[index];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: tokens.coral20,
                      foregroundColor: tokens.jet,
                      child: const Icon(LucideIcons.music, size: UAIconSize.sm),
                    ),
                    title: Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(track.primaryArtistName.isNotEmpty ? track.primaryArtistName : (track.isrc ?? 'No ISRC yet')),
                    trailing: IconButton(
                      tooltip: 'Delete track',
                      icon: const Icon(LucideIcons.trash2, size: UAIconSize.md),
                      onPressed: () => _deleteTrack(context, ref, track),
                    ),
                    onTap: () => context.push('/tracks/${track.id}'),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await context.push('/releases/${release.id}/tracks/new');
          onChanged();
        },
        icon: const Icon(LucideIcons.plus, size: UAIconSize.md),
        label: const Text('Add track'),
      ),
    );
  }
}

// ─── Artists tab ─────────────────────────────────────────────────────────

/// `ReleaseResource` doesn't return current artist credits, so this can only
/// offer a "replace credits" form (which mirrors what `storeArtists` actually
/// does server-side — it deletes and recreates the full set).
class _ArtistsTab extends ConsumerStatefulWidget {
  final String releaseId;

  const _ArtistsTab({required this.releaseId});

  @override
  ConsumerState<_ArtistsTab> createState() => _ArtistsTabState();
}

class _ArtistsTabState extends ConsumerState<_ArtistsTab> {
  final List<ReleaseArtistInput> _rows = [];
  bool _busy = false;

  void _addRow(LookupItem artist) {
    setState(() => _rows.add(ReleaseArtistInput(artistId: artist.id, artistName: artist.name)));
  }

  Future<void> _pickArtist(List<LookupItem> artists) async {
    final selected = await showModalBottomSheet<LookupItem>(
      context: context,
      builder: (context) => ListView(
        children: artists.map((a) => ListTile(title: Text(a.name), onTap: () => Navigator.pop(context, a))).toList(),
      ),
    );
    if (selected != null) _addRow(selected);
  }

  Future<void> _submit() async {
    if (_rows.isEmpty) {
      showAppSnackBar(context, 'Add at least one artist.', isError: true);
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(releaseRepositoryProvider).storeArtists(widget.releaseId, _rows);
      if (mounted) showAppSnackBar(context, 'Artist credits saved.');
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final artistsAsync = ref.watch(_artistsLookupProvider);

    return AsyncValueView(
      value: artistsAsync,
      onRetry: () => ref.invalidate(_artistsLookupProvider),
      data: (artists) => BusyOverlay(
        busy: _busy,
        child: ListView(
          padding: EdgeInsets.symmetric(
            horizontal: context.ua.screenHorizontal,
            vertical: context.ua.spaceBase,
          ),
          children: [
            Text(
              'Submitting replaces the release\'s full artist credit list.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: context.ua.mutedInk),
            ),
            SizedBox(height: context.ua.spaceMd),
            ..._rows.asMap().entries.map((entry) {
              final i = entry.key;
              final row = entry.value;
              return Card(
                child: ListTile(
                  title: Text(row.artistName),
                  subtitle: DropdownButton<String>(
                    value: row.role,
                    isExpanded: true,
                    items: releaseArtistRoles.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                    onChanged: (v) => setState(() => row.role = v ?? row.role),
                  ),
                  trailing: IconButton(
                    tooltip: 'Remove artist',
                    icon: const Icon(LucideIcons.x, size: UAIconSize.md),
                    onPressed: () => setState(() => _rows.removeAt(i)),
                  ),
                ),
              );
            }),
            SizedBox(height: context.ua.spaceSm),
            UAButton.ghost(
              label: 'Add artist',
              icon: LucideIcons.userPlus,
              onPressed: () => _pickArtist(artists),
            ),
            SizedBox(height: context.ua.spaceBase),
            UAButton.primary(
              label: 'Save artist credits',
              isLoading: _busy,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Artwork tab ─────────────────────────────────────────────────────────

class _ArtworkTab extends ConsumerStatefulWidget {
  final String releaseId;
  final String? artworkUrl;
  final VoidCallback onChanged;

  const _ArtworkTab({required this.releaseId, required this.artworkUrl, required this.onChanged});

  @override
  ConsumerState<_ArtworkTab> createState() => _ArtworkTabState();
}

class _ArtworkTabState extends ConsumerState<_ArtworkTab> {
  String? _uploadedPath;
  bool _busy = false;

  @override
  void didUpdateWidget(covariant _ArtworkTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Once the server confirms the new artwork_url, drop the local preview
    // so future rebuilds show the fetched image rather than a stale file path.
    if (widget.artworkUrl != oldWidget.artworkUrl) _uploadedPath = null;
  }

  Future<void> _pickAndUpload() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 95);
    if (picked == null) return;

    setState(() => _busy = true);
    try {
      await ref.read(releaseRepositoryProvider).storeArtwork(widget.releaseId, picked.path);
      if (!mounted) return;
      setState(() => _uploadedPath = picked.path);
      widget.onChanged();
      showAppSnackBar(context, 'Artwork uploaded.');
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _preview() {
    return UAPhoto(
      filePath: _uploadedPath,
      networkUrl: _uploadedPath == null ? widget.artworkUrl : null,
      semanticLabel: 'Release artwork preview',
      width: 220,
      height: 220,
      fallbackIcon: LucideIcons.image,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    return BusyOverlay(
      busy: _busy,
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(tokens.spaceLg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _preview(),
              SizedBox(height: tokens.spaceSm),
              Text(
                'Square JPG, min 1400×1400px.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: tokens.mutedInk),
              ),
              SizedBox(height: tokens.spaceBase),
              UAButton.primary(
                label: 'Upload artwork',
                isLoading: _busy,
                onPressed: _pickAndUpload,
                icon: LucideIcons.upload,
                expand: false,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Checklist tab ───────────────────────────────────────────────────────

/// No GET endpoint returns the current checklist state, so this always
/// starts unchecked — resubmit before the release is (re)submitted.
class _ChecklistTab extends ConsumerStatefulWidget {
  final String releaseId;

  const _ChecklistTab({required this.releaseId});

  @override
  ConsumerState<_ChecklistTab> createState() => _ChecklistTabState();
}

class _ChecklistTabState extends ConsumerState<_ChecklistTab> {
  bool _explicit = false;
  bool _distribution = false;
  bool _naming = false;
  bool _busy = false;

  Future<void> _submit() async {
    setState(() => _busy = true);
    try {
      await ref.read(releaseRepositoryProvider).storeChecklist(
            widget.releaseId,
            explicitAcknowledged: _explicit,
            distributionAuthorized: _distribution,
            namingCompliance: _naming,
          );
      if (mounted) showAppSnackBar(context, 'Checklist saved.');
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    return BusyOverlay(
      busy: _busy,
      child: ListView(
        padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
        children: [
          SwitchListTile(
            title: const Text('Explicit content acknowledged'),
            value: _explicit,
            onChanged: (v) => setState(() => _explicit = v),
          ),
          SwitchListTile(
            title: const Text('Distribution authorized'),
            value: _distribution,
            onChanged: (v) => setState(() => _distribution = v),
          ),
          SwitchListTile(
            title: const Text('Naming complies with store guidelines'),
            value: _naming,
            onChanged: (v) => setState(() => _naming = v),
          ),
          SizedBox(height: tokens.spaceBase),
          UAButton.primary(label: 'Save checklist', isLoading: _busy, onPressed: _submit),
        ],
      ),
    );
  }
}

// ─── Admin tab ───────────────────────────────────────────────────────────

class _AdminTab extends ConsumerStatefulWidget {
  final ReleaseModel release;
  final VoidCallback onChanged;

  const _AdminTab({required this.release, required this.onChanged});

  @override
  ConsumerState<_AdminTab> createState() => _AdminTabState();
}

class _AdminTabState extends ConsumerState<_AdminTab> {
  bool _busy = false;
  String _statusOverride = 'draft';
  final _editHistoryIdController = TextEditingController();
  final _trackEditIdController = TextEditingController();
  final _adminNotesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _statusOverride = widget.release.status;
  }

  @override
  void dispose() {
    _editHistoryIdController.dispose();
    _trackEditIdController.dispose();
    _adminNotesController.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action, {String? successMessage}) async {
    setState(() => _busy = true);
    try {
      await action();
      widget.onChanged();
      if (successMessage != null && mounted) showAppSnackBar(context, successMessage);
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmedAction(String title, String message, Future<void> Function() action, {String? successMessage}) async {
    final confirmed = await confirmDialog(context, title: title, message: message, confirmLabel: title);
    if (!confirmed) return;
    await _run(action, successMessage: successMessage);
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.read(releaseRepositoryProvider);
    final id = widget.release.id;

    final tokens = context.ua;
    return BusyOverlay(
      busy: _busy,
      child: ListView(
        padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
        children: [
          SectionCard(
            title: 'Workflow',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                UAButton.primary(
                  label: 'Approve',
                  isLoading: _busy,
                  onPressed: () => _confirmedAction('Approve', 'Approve this release?', () => repo.approve(id), successMessage: 'Release approved.'),
                ),
                SizedBox(height: tokens.spaceSm),
                UAButton.ghost(
                  label: 'Reject',
                  isLoading: _busy,
                  onPressed: () => _confirmedAction('Reject', 'Reject this release?', () => repo.reject(id), successMessage: 'Release rejected.'),
                ),
                SizedBox(height: tokens.spaceSm),
                UAButton.secondary(
                  label: 'Mark as live',
                  isLoading: _busy,
                  onPressed: () => _confirmedAction('Mark as live', 'Mark this release live?', () => repo.markAsLive(id), successMessage: 'Release marked live.'),
                ),
                SizedBox(height: tokens.spaceSm),
                UAButton.ghost(
                  label: 'Force takedown',
                  isLoading: _busy,
                  onPressed: () => _confirmedAction('Force takedown', 'Force takedown of this release?', () => repo.takedown(id), successMessage: 'Release taken down.'),
                ),
              ],
            ),
          ),
          SizedBox(height: tokens.spaceBase),
          SectionCard(
            title: 'Override status',
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  initialValue: releaseAdminStatuses.contains(_statusOverride) ? _statusOverride : releaseAdminStatuses.first,
                  items: releaseAdminStatuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                  onChanged: (v) => setState(() => _statusOverride = v ?? _statusOverride),
                ),
                SizedBox(height: tokens.spaceSm),
                UAButton.primary(
                  label: 'Update status',
                  isLoading: _busy,
                  onPressed: () => _confirmedAction(
                    'Update status',
                    'Set status to "$_statusOverride"?',
                    () => repo.updateStatus(id, _statusOverride),
                    successMessage: 'Status updated.',
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: context.ua.spaceBase),
          SectionCard(
            title: 'Resolve edit / takedown / track-edit requests',
            child: Column(
              children: [
                Text(
                  'The API doesn\'t expose a list of pending requests, so resolve one by its edit-history / track-edit id.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: context.ua.mutedInk),
                ),
                SizedBox(height: context.ua.spaceMd),
                TextField(
                  controller: _editHistoryIdController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Edit history ID'),
                ),
                SizedBox(height: context.ua.spaceSm),
                TextField(
                  controller: _trackEditIdController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Track edit ID'),
                ),
                SizedBox(height: context.ua.spaceSm),
                TextField(
                  controller: _adminNotesController,
                  decoration: const InputDecoration(labelText: 'Admin notes (optional)'),
                ),
                SizedBox(height: context.ua.spaceMd),
                Wrap(
                  spacing: context.ua.spaceSm,
                  runSpacing: context.ua.spaceSm,
                  children: [
                    OutlinedButton(
                      onPressed: () => _run(
                          () => repo.approveEdit(id, _editHistoryIdController.text.trim(), adminNotes: _adminNotesController.text.trim()),
                          successMessage: 'Edit approved.'),
                      child: const Text('Approve edit'),
                    ),
                    OutlinedButton(
                      onPressed: () => _run(
                          () => repo.rejectEdit(id, _editHistoryIdController.text.trim(), adminNotes: _adminNotesController.text.trim()),
                          successMessage: 'Edit rejected.'),
                      child: const Text('Reject edit'),
                    ),
                    OutlinedButton(
                      onPressed: () => _run(
                          () => repo.approveTakedownRequest(id, _editHistoryIdController.text.trim(), adminNotes: _adminNotesController.text.trim()),
                          successMessage: 'Takedown approved.'),
                      child: const Text('Approve takedown'),
                    ),
                    OutlinedButton(
                      onPressed: () => _run(
                          () => repo.approveTrackEdit(id, _trackEditIdController.text.trim(), adminNotes: _adminNotesController.text.trim()),
                          successMessage: 'Track edit approved.'),
                      child: const Text('Approve track edit'),
                    ),
                    OutlinedButton(
                      onPressed: () => _run(
                          () => repo.rejectTrackEdit(id, _trackEditIdController.text.trim(), adminNotes: _adminNotesController.text.trim()),
                          successMessage: 'Track edit rejected.'),
                      child: const Text('Reject track edit'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
