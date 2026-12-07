import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/api_providers.dart';
import '../../core/auth/auth_provider.dart';
import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/utils/file_download_helper.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import '../../models/paginated.dart';
import 'track_models.dart';
import 'track_repository.dart';

final _trackDetailProvider = FutureProvider.autoDispose.family<TrackModel, String>((ref, id) {
  return ref.watch(trackRepositoryProvider).show(id);
});

class TrackDetailScreen extends ConsumerStatefulWidget {
  final String trackId;

  const TrackDetailScreen({super.key, required this.trackId});

  @override
  ConsumerState<TrackDetailScreen> createState() => _TrackDetailScreenState();
}

class _TrackDetailScreenState extends ConsumerState<TrackDetailScreen> with SingleTickerProviderStateMixin {
  late final _tabController = TabController(length: 3, vsync: this);

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _refresh() => ref.invalidate(_trackDetailProvider(widget.trackId));

  @override
  Widget build(BuildContext context) {
    final trackAsync = ref.watch(_trackDetailProvider(widget.trackId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Track'),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.pencil, size: UAIconSize.md),
            tooltip: 'Edit track',
            onPressed: () async {
              await context.push('/tracks/${widget.trackId}/edit');
              _refresh();
            },
          ),
        ],
        bottom: TabBar(controller: _tabController, tabs: const [Tab(text: 'Info'), Tab(text: 'Licenses'), Tab(text: 'Splits')]),
      ),
      body: AsyncValueView(
        value: trackAsync,
        onRetry: _refresh,
        data: (track) => TabBarView(
          controller: _tabController,
          children: [
            _InfoTab(track: track, onChanged: _refresh),
            _LicensesTab(trackId: track.id),
            _SplitsTab(trackId: track.id),
          ],
        ),
      ),
    );
  }
}

class _InfoTab extends ConsumerStatefulWidget {
  final TrackModel track;
  final VoidCallback onChanged;

  const _InfoTab({required this.track, required this.onChanged});

  @override
  ConsumerState<_InfoTab> createState() => _InfoTabState();
}

class _InfoTabState extends ConsumerState<_InfoTab> {
  bool _busy = false;

  Future<void> _editIsrc() async {
    final controller = TextEditingController(text: widget.track.isrc ?? '');
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Assign ISRC'),
        content: TextField(controller: controller, decoration: const InputDecoration(labelText: 'ISRC')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save')),
        ],
      ),
    );
    if (saved != true) return;

    setState(() => _busy = true);
    try {
      await ref.read(trackRepositoryProvider).updateIsrc(widget.track.id, controller.text.trim().isEmpty ? null : controller.text.trim());
      widget.onChanged();
      if (mounted) showAppSnackBar(context, 'ISRC updated.');
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProviderUserOrThrow);
    final track = widget.track;
    final tokens = context.ua;

    return AbsorbPointer(
      absorbing: _busy,
      child: ListView(
        padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
        children: [
          SectionCard(
            title: 'Details',
            child: Column(
              children: [
                LabeledValue(label: 'Title', value: track.title),
                if (track.mixVersion != null && track.mixVersion!.isNotEmpty) LabeledValue(label: 'Mix version', value: track.mixVersion!),
                LabeledValue(label: 'ISRC', value: track.isrc ?? 'Not assigned'),
                LabeledValue(label: 'Duration', value: track.duration != null ? '${(track.duration! / 60).floor()}:${(track.duration! % 60).toString().padLeft(2, '0')}' : '—'),
                LabeledValue(label: 'Explicit', value: track.explicit ? 'Yes' : 'No'),
              ],
            ),
          ),
          if (track.artists.isNotEmpty) ...[
            SizedBox(height: tokens.spaceBase),
            SectionCard(
              title: 'Artists',
              child: Column(
                children: track.artists.map((a) => LabeledValue(label: a.role, value: a.name)).toList(),
              ),
            ),
          ],
          if (user.isAdmin) ...[
            SizedBox(height: tokens.spaceBase),
            UAButton.ghost(
              label: 'Assign ISRC',
              isLoading: _busy,
              onPressed: _editIsrc,
              icon: LucideIcons.hash,
            ),
          ],
        ],
      ),
    );
  }
}

class _LicensesTab extends ConsumerStatefulWidget {
  final String trackId;

  const _LicensesTab({required this.trackId});

  @override
  ConsumerState<_LicensesTab> createState() => _LicensesTabState();
}

class _LicensesTabState extends ConsumerState<_LicensesTab> {
  final _listKey = GlobalKey<PaginatedListViewState<TrackLicenseModel>>();

  Future<void> _addOrEditLicense({TrackLicenseModel? existing}) async {
    var type = existing?.type ?? trackLicenseTypes.first;
    var status = existing?.status ?? trackLicenseStatuses.first;
    final termsController = TextEditingController(text: existing?.terms ?? '');
    String? filePath;
    var expiresAt = existing?.expiresAt != null ? DateTime.tryParse(existing!.expiresAt!) : null;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'Add license' : 'Edit license'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: type,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: trackLicenseTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                  onChanged: (v) => setDialogState(() => type = v ?? type),
                ),
                DropdownButtonFormField<String>(
                  initialValue: status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: trackLicenseStatuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                  onChanged: (v) => setDialogState(() => status = v ?? status),
                ),
                TextField(controller: termsController, maxLines: 3, decoration: const InputDecoration(labelText: 'Terms (optional)')),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Expires at (optional)'),
                  subtitle: Text(expiresAt != null ? AppFormatters.date(expiresAt!.toIso8601String()) : 'None'),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: dialogContext,
                      initialDate: DateTime.now().add(const Duration(days: 365)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) setDialogState(() => expiresAt = picked);
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(existing == null ? 'License document (optional)' : 'Replace document (optional)'),
                  subtitle: Text(filePath?.split('/').last ?? 'None selected'),
                  trailing: const Icon(LucideIcons.paperclip, size: UAIconSize.md),
                  onTap: () async {
                    final result = await FilePicker.platform.pickFiles(
                      type: FileType.custom,
                      allowedExtensions: ['pdf', 'doc', 'docx', 'zip', 'png', 'jpg', 'jpeg'],
                    );
                    if (result != null && result.files.single.path != null) {
                      setDialogState(() => filePath = result.files.single.path);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Save')),
          ],
        ),
      ),
    );

    if (saved != true) return;
    final isoExpiresAt = expiresAt != null
        ? '${expiresAt!.year.toString().padLeft(4, '0')}-${expiresAt!.month.toString().padLeft(2, '0')}-${expiresAt!.day.toString().padLeft(2, '0')}'
        : null;

    try {
      final repo = ref.read(trackRepositoryProvider);
      if (existing == null) {
        await repo.createLicense(widget.trackId, type: type, terms: termsController.text.trim(), status: status, expiresAt: isoExpiresAt, licenseFilePath: filePath);
      } else {
        await repo.updateLicense(widget.trackId, existing.id, type: type, terms: termsController.text.trim(), status: status, expiresAt: isoExpiresAt, licenseFilePath: filePath);
      }
      _listKey.currentState?.refresh();
      if (mounted) showAppSnackBar(context, 'License saved.');
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  Future<void> _deleteLicense(TrackLicenseModel license) async {
    final confirmed = await confirmDialog(context, title: 'Delete license', message: 'Delete this license record?', confirmLabel: 'Delete');
    if (!confirmed) return;
    try {
      await ref.read(trackRepositoryProvider).deleteLicense(widget.trackId, license.id);
      _listKey.currentState?.refresh();
      if (mounted) showAppSnackBar(context, 'License removed.');
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  Future<void> _downloadLicense(TrackLicenseModel license) async {
    await downloadAndOpen(
      context,
      client: ref.read(apiClientProvider),
      path: ref.read(trackRepositoryProvider).licensePdfPath(widget.trackId, license.id),
      fileName: 'license-${license.id}.pdf',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PaginatedListView<TrackLicenseModel>(
        key: _listKey,
        fetchPage: (page) async {
          final licenses = await ref.read(trackRepositoryProvider).licenses(widget.trackId);
          return Paginated<TrackLicenseModel>(items: licenses, currentPage: 1, lastPage: 1, total: licenses.length);
        },
        emptyIcon: LucideIcons.fileText,
        emptyTitle: 'No license records.',
        itemBuilder: (context, license) => Card(
          child: ListTile(
            title: Text(license.type),
            subtitle: Text('${license.status}${license.expiresAt != null ? ' · expires ${AppFormatters.date(license.expiresAt)}' : ''}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (license.filePath != null)
                  IconButton(
                    tooltip: 'Download license',
                    icon: const Icon(LucideIcons.download, size: UAIconSize.md),
                    onPressed: () => _downloadLicense(license),
                  ),
                IconButton(
                  tooltip: 'Edit license',
                  icon: const Icon(LucideIcons.pencil, size: UAIconSize.md),
                  onPressed: () => _addOrEditLicense(existing: license),
                ),
                IconButton(
                  tooltip: 'Delete license',
                  icon: const Icon(LucideIcons.trash2, size: UAIconSize.md),
                  onPressed: () => _deleteLicense(license),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add license',
        onPressed: () => _addOrEditLicense(),
        child: const Icon(LucideIcons.plus, size: UAIconSize.md),
      ),
    );
  }
}

/// There's no `GET .../splits` endpoint — only `PUT` which fully replaces the
/// split configuration — so this editor always starts empty and warns before
/// submitting rather than pretending to show "current" splits.
class _SplitsTab extends ConsumerStatefulWidget {
  final String trackId;

  const _SplitsTab({required this.trackId});

  @override
  ConsumerState<_SplitsTab> createState() => _SplitsTabState();
}

class _SplitsTabState extends ConsumerState<_SplitsTab> {
  final List<TrackSplitModel> _rows = [];
  bool _busy = false;

  void _addRow() {
    setState(() => _rows.add(TrackSplitModel(userId: 0, percentage: 0)));
  }

  Future<void> _submit() async {
    final total = _rows.fold<double>(0, (sum, r) => sum + r.percentage);
    if (_rows.isNotEmpty && (total - 100).abs() > 0.01) {
      showAppSnackBar(context, 'Split percentages must total exactly 100% (currently $total%).', isError: true);
      return;
    }

    setState(() => _busy = true);
    try {
      final saved = await ref.read(trackRepositoryProvider).updateSplits(widget.trackId, _rows);
      if (!mounted) return;
      setState(() {
        _rows
          ..clear()
          ..addAll(saved);
      });
      showAppSnackBar(context, 'Splits saved.');
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    return AbsorbPointer(
      absorbing: _busy,
      child: ListView(
        padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
        children: [
          Text(
            'Saving replaces the current split configuration.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: tokens.mutedInk),
          ),
          SizedBox(height: tokens.spaceMd),
          ..._rows.asMap().entries.map((entry) {
            final i = entry.key;
            final row = entry.value;
            return Card(
              child: Padding(
                padding: EdgeInsets.all(tokens.spaceMd),
                child: Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        initialValue: row.userId == 0 ? '' : row.userId.toString(),
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'User ID'),
                        onChanged: (v) => _rows[i] = TrackSplitModel(userId: int.tryParse(v) ?? 0, percentage: row.percentage, role: row.role),
                      ),
                    ),
                    SizedBox(width: tokens.spaceSm),
                    Expanded(
                      child: TextFormField(
                        initialValue: row.percentage == 0 ? '' : row.percentage.toString(),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: '%'),
                        onChanged: (v) => _rows[i] = TrackSplitModel(userId: row.userId, percentage: double.tryParse(v) ?? 0, role: row.role),
                      ),
                    ),
                    SizedBox(width: tokens.spaceSm),
                    Expanded(
                      child: TextFormField(
                        initialValue: row.role,
                        decoration: const InputDecoration(labelText: 'Role'),
                        onChanged: (v) => _rows[i] = TrackSplitModel(userId: row.userId, percentage: row.percentage, role: v),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Remove split',
                      icon: const Icon(LucideIcons.x, size: UAIconSize.md),
                      onPressed: () => setState(() => _rows.removeAt(i)),
                    ),
                  ],
                ),
              ),
            );
          }),
          UAButton.ghost(label: 'Add split', icon: LucideIcons.plus, onPressed: _addRow),
          SizedBox(height: tokens.spaceBase),
          UAButton.primary(label: 'Save splits', isLoading: _busy, onPressed: _submit),
        ],
      ),
    );
  }
}
