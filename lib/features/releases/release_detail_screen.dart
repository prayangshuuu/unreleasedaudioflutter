import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/api/api_exception.dart';
import '../../core/auth/auth_provider.dart';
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

final _releaseExpensesProvider = FutureProvider.autoDispose.family<List<ExpenseModel>, String>((ref, id) {
  return ref.watch(releaseRepositoryProvider).expenses(id);
});

final _artistsLookupProvider = FutureProvider.autoDispose<List<LookupItem>>((ref) {
  return ref.watch(catalogLookupRepositoryProvider).artists();
});

const _tabTitles = ['Info', 'Tracks', 'Artists', 'Artwork', 'Checklist', 'Expenses'];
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
            icon: const Icon(Icons.edit_outlined),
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
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(release.title, style: Theme.of(context).textTheme.titleLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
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
                  _ExpensesTab(releaseId: release.id),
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
    return AbsorbPointer(
      absorbing: _busy,
      child: ListView(
        padding: const EdgeInsets.all(16),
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
          const SizedBox(height: 16),
          if (release.status == 'draft')
            AppButton(label: 'Submit for review', isLoading: _busy, onPressed: _submit, icon: Icons.send_outlined),
          if (['approved', 'live', 'distributed'].contains(release.status)) ...[
            const SizedBox(height: 8),
            AppOutlinedButton(label: 'Request takedown', isLoading: _busy, onPressed: _requestTakedown, icon: Icons.remove_circle_outline),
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
    return Scaffold(
      body: release.tracks.isEmpty
          ? const EmptyState(icon: Icons.music_note_outlined, title: 'No tracks yet', subtitle: 'Add a track to get started.')
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: release.tracks.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final track = release.tracks[index];
                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.music_note_outlined)),
                    title: Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(track.primaryArtistName.isNotEmpty ? track.primaryArtistName : (track.isrc ?? 'No ISRC yet')),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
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
        icon: const Icon(Icons.add),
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
      data: (artists) => AbsorbPointer(
        absorbing: _busy,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Submitting replaces the release\'s full artist credit list.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.outline),
            ),
            const SizedBox(height: 12),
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
                  trailing: IconButton(icon: const Icon(Icons.close), onPressed: () => setState(() => _rows.removeAt(i))),
                ),
              );
            }),
            const SizedBox(height: 8),
            AppOutlinedButton(label: 'Add artist', icon: Icons.person_add_alt_1_outlined, onPressed: () => _pickArtist(artists)),
            const SizedBox(height: 16),
            AppButton(label: 'Save artist credits', isLoading: _busy, onPressed: _submit),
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
    if (_uploadedPath != null) {
      return Image.file(File(_uploadedPath!), width: 220, height: 220, fit: BoxFit.cover);
    }
    if (widget.artworkUrl != null) {
      return Image.network(
        widget.artworkUrl!,
        width: 220,
        height: 220,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : SizedBox(
                width: 220,
                height: 220,
                child: Center(child: CircularProgressIndicator(value: progress.expectedTotalBytes != null ? progress.cumulativeBytesLoaded / progress.expectedTotalBytes! : null)),
              ),
        errorBuilder: (context, error, stackTrace) => Container(
          width: 220,
          height: 220,
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: const Icon(Icons.broken_image_outlined, size: 48),
        ),
      );
    }
    return Container(
      width: 220,
      height: 220,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Icon(Icons.image_outlined, size: 48),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AbsorbPointer(
      absorbing: _busy,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(borderRadius: BorderRadius.circular(12), child: _preview()),
              const SizedBox(height: 8),
              Text(
                'Square JPG, min 1400×1400px.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.outline),
              ),
              const SizedBox(height: 16),
              AppButton(label: 'Upload artwork', isLoading: _busy, onPressed: _pickAndUpload, icon: Icons.upload_outlined, expand: false),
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
    return AbsorbPointer(
      absorbing: _busy,
      child: ListView(
        padding: const EdgeInsets.all(16),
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
          const SizedBox(height: 16),
          AppButton(label: 'Save checklist', isLoading: _busy, onPressed: _submit),
        ],
      ),
    );
  }
}

// ─── Expenses tab ────────────────────────────────────────────────────────

class _ExpensesTab extends ConsumerWidget {
  final String releaseId;

  const _ExpensesTab({required this.releaseId});

  Future<void> _addExpense(BuildContext context, WidgetRef ref) async {
    final descController = TextEditingController();
    final amountController = TextEditingController();
    var type = expenseTypes.first;
    var date = DateTime.now();

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Record expense'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: type,
                decoration: const InputDecoration(labelText: 'Type'),
                items: expenseTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                onChanged: (v) => setDialogState(() => type = v ?? type),
              ),
              TextField(controller: descController, decoration: const InputDecoration(labelText: 'Description')),
              TextField(
                controller: amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Amount'),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Date incurred'),
                subtitle: Text(AppFormatters.date(date.toIso8601String())),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: dialogContext,
                    initialDate: date,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) setDialogState(() => date = picked);
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Save')),
          ],
        ),
      ),
    );

    if (saved != true) return;
    final amount = double.tryParse(amountController.text.trim());
    if (amount == null || descController.text.trim().isEmpty) {
      if (context.mounted) showAppSnackBar(context, 'Enter a valid description and amount.', isError: true);
      return;
    }

    try {
      await ref.read(releaseRepositoryProvider).storeExpense(
            releaseId,
            type: type,
            description: descController.text.trim(),
            amount: amount,
            dateIncurred: '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
          );
      ref.invalidate(_releaseExpensesProvider(releaseId));
      if (context.mounted) showAppSnackBar(context, 'Expense recorded.');
    } on ApiException catch (e) {
      if (context.mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  Future<void> _deleteExpense(BuildContext context, WidgetRef ref, ExpenseModel expense) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Delete expense',
      message: 'Delete "${expense.description}"?',
      confirmLabel: 'Delete',
    );
    if (!confirmed) return;
    try {
      await ref.read(releaseRepositoryProvider).destroyExpense(releaseId, expense.id);
      ref.invalidate(_releaseExpensesProvider(releaseId));
      if (context.mounted) showAppSnackBar(context, 'Expense removed.');
    } on ApiException catch (e) {
      if (context.mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expensesAsync = ref.watch(_releaseExpensesProvider(releaseId));

    return Scaffold(
      body: AsyncValueView(
        value: expensesAsync,
        onRetry: () => ref.invalidate(_releaseExpensesProvider(releaseId)),
        isEmpty: (data) => data.isEmpty,
        emptyBuilder: (context) => const EmptyState(icon: Icons.receipt_long_outlined, title: 'No expenses recorded'),
        data: (expenses) => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: expenses.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final expense = expenses[index];
            return Card(
              child: ListTile(
                title: Text(expense.description),
                subtitle: Text('${expense.type} · ${AppFormatters.date(expense.dateIncurred)}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(AppFormatters.currency(expense.amount)),
                    if (expense.canDelete)
                      IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => _deleteExpense(context, ref, expense)),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addExpense(context, ref),
        child: const Icon(Icons.add),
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

    return AbsorbPointer(
      absorbing: _busy,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            title: 'Workflow',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppButton(
                  label: 'Approve',
                  color: Colors.green,
                  isLoading: _busy,
                  onPressed: () => _confirmedAction('Approve', 'Approve this release?', () => repo.approve(id), successMessage: 'Release approved.'),
                ),
                const SizedBox(height: 8),
                AppOutlinedButton(
                  label: 'Reject',
                  isLoading: _busy,
                  onPressed: () => _confirmedAction('Reject', 'Reject this release?', () => repo.reject(id), successMessage: 'Release rejected.'),
                ),
                const SizedBox(height: 8),
                AppButton(
                  label: 'Mark as live',
                  isLoading: _busy,
                  onPressed: () => _confirmedAction('Mark as live', 'Mark this release live?', () => repo.markAsLive(id), successMessage: 'Release marked live.'),
                ),
                const SizedBox(height: 8),
                AppOutlinedButton(
                  label: 'Force takedown',
                  isLoading: _busy,
                  onPressed: () => _confirmedAction('Force takedown', 'Force takedown of this release?', () => repo.takedown(id), successMessage: 'Release taken down.'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'Override status',
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  initialValue: releaseAdminStatuses.contains(_statusOverride) ? _statusOverride : releaseAdminStatuses.first,
                  items: releaseAdminStatuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                  onChanged: (v) => setState(() => _statusOverride = v ?? _statusOverride),
                ),
                const SizedBox(height: 8),
                AppButton(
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
          const SizedBox(height: 16),
          SectionCard(
            title: 'Resolve edit / takedown / track-edit requests',
            child: Column(
              children: [
                Text(
                  'The API doesn\'t expose a list of pending requests, so resolve one by its edit-history / track-edit id.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.outline),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _editHistoryIdController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Edit history ID'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _trackEditIdController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Track edit ID'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _adminNotesController,
                  decoration: const InputDecoration(labelText: 'Admin notes (optional)'),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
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
