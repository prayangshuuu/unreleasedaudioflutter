import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/api/api_exception.dart';
import '../../core/auth/auth_provider.dart';
import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/widgets/widgets.dart';
import 'catalog_lookup.dart';
import 'release_models.dart';
import 'release_repository.dart';

class _FormLookupData {
  final ReleaseModel? release;
  final List<LookupItem> labels;
  final List<GenreLookup> genres;
  final List<LookupItem> languages;

  _FormLookupData({this.release, required this.labels, required this.genres, required this.languages});
}

final _releaseFormDataProvider = FutureProvider.autoDispose.family<_FormLookupData, String?>((ref, releaseId) async {
  final releaseRepo = ref.watch(releaseRepositoryProvider);
  final catalogRepo = ref.watch(catalogLookupRepositoryProvider);

  final results = await Future.wait([
    releaseId != null ? releaseRepo.show(releaseId) : Future<ReleaseModel?>.value(null),
    catalogRepo.labels(),
    catalogRepo.genres(),
    catalogRepo.languages(),
  ]);

  return _FormLookupData(
    release: results[0] as ReleaseModel?,
    labels: results[1] as List<LookupItem>,
    genres: results[2] as List<GenreLookup>,
    languages: results[3] as List<LookupItem>,
  );
});

/// Handles both create and edit. Create has two very different shapes:
///  - Admin: full metadata form up front (owner + label required by the API).
///  - Customer: `POST /releases` only creates a blank draft (audio or video)
///    — so this screen offers a content-type choice, then hands off to
///    edit mode (`/releases/:id/edit` for audio, `/video-releases/:id` for
///    video) to fill in the rest.
class ReleaseFormScreen extends ConsumerWidget {
  final String? releaseId;

  const ReleaseFormScreen({super.key, this.releaseId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProviderUserOrThrow);
    final isEdit = releaseId != null;

    if (!isEdit && !user.isAdmin) {
      return const _CustomerCreateDraftScreen();
    }

    final dataAsync = ref.watch(_releaseFormDataProvider(releaseId));

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit release' : 'New release')),
      body: AsyncValueView(
        value: dataAsync,
        onRetry: () => ref.invalidate(_releaseFormDataProvider(releaseId)),
        data: (data) => _ReleaseInfoForm(releaseId: releaseId, initial: data, isAdminCreate: !isEdit && user.isAdmin),
      ),
    );
  }
}

class _CustomerCreateDraftScreen extends ConsumerStatefulWidget {
  const _CustomerCreateDraftScreen();

  @override
  ConsumerState<_CustomerCreateDraftScreen> createState() => _CustomerCreateDraftScreenState();
}

class _CustomerCreateDraftScreenState extends ConsumerState<_CustomerCreateDraftScreen> {
  bool _busy = false;

  Future<void> _createDraft(String contentType) async {
    setState(() => _busy = true);
    try {
      final release = await ref.read(releaseRepositoryProvider).createDraft(contentType: contentType);
      if (!mounted) return;
      context.pushReplacement(
        contentType == 'video' ? '/video-releases/${release.id}' : '/releases/${release.id}/edit',
      );
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    return Scaffold(
      appBar: AppBar(title: const Text('New release')),
      body: Padding(
        padding: EdgeInsets.all(tokens.spaceLg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const UAIcon(LucideIcons.disc3, size: UAIconScale.xl),
            SizedBox(height: tokens.spaceBase),
            Text('Start a new release', style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
            SizedBox(height: tokens.spaceSm),
            Text(
              'We\'ll open a draft first. Add artwork, audio, and tracks next.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: tokens.mutedInk),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: tokens.spaceLg),
            UAButton.primary(
              label: 'New audio release',
              isLoading: _busy,
              onPressed: () => _createDraft('audio'),
              icon: LucideIcons.disc3,
            ),
            SizedBox(height: tokens.spaceMd),
            UAButton.secondary(
              label: 'New video release',
              isLoading: _busy,
              onPressed: () => _createDraft('video'),
              icon: LucideIcons.film,
            ),
          ],
        ),
      ),
    );
  }
}

class _ReleaseInfoForm extends ConsumerStatefulWidget {
  final String? releaseId;
  final _FormLookupData initial;
  final bool isAdminCreate;

  const _ReleaseInfoForm({required this.releaseId, required this.initial, required this.isAdminCreate});

  @override
  ConsumerState<_ReleaseInfoForm> createState() => _ReleaseInfoFormState();
}

class _ReleaseInfoFormState extends ConsumerState<_ReleaseInfoForm> {
  final _formKey = GlobalKey<FormState>();
  late final _titleController = TextEditingController(text: widget.initial.release?.title == 'Untitled Release' ? '' : widget.initial.release?.title ?? '');
  late final _copyrightHolderController = TextEditingController();
  late final _copyrightYearController = TextEditingController(text: DateTime.now().year.toString());
  late final _productionHolderController = TextEditingController();
  late final _productionYearController = TextEditingController(text: DateTime.now().year.toString());
  late final _upcController = TextEditingController(text: widget.initial.release?.upc ?? '');
  late final _ownerUserIdController = TextEditingController();

  late String _type = widget.initial.release?.type ?? 'single';
  String? _labelId;
  String? _primaryGenreId;
  String? _secondaryGenreId;
  String? _languageId;
  DateTime? _releaseDate;
  bool _previouslyReleased = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final release = widget.initial.release;
    if (release?.releaseDate != null) {
      _releaseDate = DateTime.tryParse(release!.releaseDate!);
    }
    // Best-effort pre-fill: ReleaseResource only returns label/genre display
    // names, not their ids, so we match by name against the picker lists.
    if (release?.label != null) {
      final match = widget.initial.labels.where((l) => l.name == release!.label).toList();
      if (match.isNotEmpty) _labelId = match.first.id;
    }
    if (release?.genre != null) {
      final match = widget.initial.genres.where((g) => g.name == release!.genre).toList();
      if (match.isNotEmpty) _primaryGenreId = match.first.id;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _copyrightHolderController.dispose();
    _copyrightYearController.dispose();
    _productionHolderController.dispose();
    _productionYearController.dispose();
    _upcController.dispose();
    _ownerUserIdController.dispose();
    super.dispose();
  }

  List<LookupItem> get _secondaryGenreOptions =>
      widget.initial.genres.where((g) => g.id == _primaryGenreId).expand((g) => g.subGenres).toList();

  Future<void> _pickReleaseDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _releaseDate ?? DateTime.now(),
      firstDate: DateTime(1980),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _releaseDate = picked);
  }

  String _isoDate(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_labelId == null || _primaryGenreId == null || _languageId == null || _releaseDate == null) {
      showAppSnackBar(context, 'Fill in label, genre, language, and release date.', isError: true);
      return;
    }

    setState(() => _busy = true);
    try {
      final repo = ref.read(releaseRepositoryProvider);

      if (widget.isAdminCreate) {
        final ownerId = int.tryParse(_ownerUserIdController.text.trim());
        if (ownerId == null) {
          showAppSnackBar(context, 'Owner user ID must be a number.', isError: true);
          setState(() => _busy = false);
          return;
        }
        final release = await repo.createAsAdmin(
          title: _titleController.text.trim(),
          type: _type,
          createdBy: ownerId,
          labelId: int.parse(_labelId!),
          releaseDate: _isoDate(_releaseDate!),
          languageId: int.parse(_languageId!),
          primaryGenreId: int.parse(_primaryGenreId!),
          secondaryGenreId: _secondaryGenreId != null ? int.parse(_secondaryGenreId!) : null,
          previouslyReleased: _previouslyReleased,
        );
        if (!mounted) return;
        showAppSnackBar(context, 'Release created.');
        context.pushReplacement('/releases/${release.id}');
        return;
      }

      final release = await repo.updateInfo(
        widget.releaseId!,
        title: _titleController.text.trim(),
        type: _type,
        labelId: _labelId!,
        copyrightHolder: _copyrightHolderController.text.trim(),
        copyrightYear: int.tryParse(_copyrightYearController.text.trim()) ?? DateTime.now().year,
        productionHolder: _productionHolderController.text.trim(),
        productionYear: int.tryParse(_productionYearController.text.trim()) ?? DateTime.now().year,
        primaryGenreId: _primaryGenreId!,
        secondaryGenreId: _secondaryGenreId,
        languageId: _languageId!,
        releaseDate: _isoDate(_releaseDate!),
        previouslyReleased: _previouslyReleased,
        upc: _upcController.text.trim().isEmpty ? null : _upcController.text.trim(),
      );
      if (!mounted) return;
      showAppSnackBar(context, 'Release updated.');
      context.pop(release);
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.fieldError('title') ?? e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    return AbsorbPointer(
      absorbing: _busy,
      child: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
          children: [
            if (widget.isAdminCreate) ...[
              TextFormField(
                controller: _ownerUserIdController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Owner user ID'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              SizedBox(height: tokens.spaceMd),
            ],
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Title is required' : null,
            ),
            SizedBox(height: tokens.spaceMd),
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Type'),
              items: releaseTypes.map((t) => DropdownMenuItem(value: t, child: Text(t.toUpperCase()))).toList(),
              onChanged: (v) => setState(() => _type = v ?? _type),
            ),
            SizedBox(height: tokens.spaceMd),
            DropdownButtonFormField<String>(
              initialValue: _labelId,
              decoration: const InputDecoration(labelText: 'Label'),
              items: widget.initial.labels.map((l) => DropdownMenuItem(value: l.id, child: Text(l.name))).toList(),
              onChanged: (v) => setState(() => _labelId = v),
              validator: (v) => v == null ? 'Required' : null,
            ),
            SizedBox(height: tokens.spaceMd),
            DropdownButtonFormField<String>(
              initialValue: _primaryGenreId,
              decoration: const InputDecoration(labelText: 'Primary genre'),
              items: widget.initial.genres.map((g) => DropdownMenuItem(value: g.id, child: Text(g.name))).toList(),
              onChanged: (v) => setState(() {
                _primaryGenreId = v;
                _secondaryGenreId = null;
              }),
              validator: (v) => v == null ? 'Required' : null,
            ),
            if (_secondaryGenreOptions.isNotEmpty) ...[
              SizedBox(height: tokens.spaceMd),
              DropdownButtonFormField<String>(
                initialValue: _secondaryGenreId,
                decoration: const InputDecoration(labelText: 'Sub-genre (optional)'),
                items: [
                  const DropdownMenuItem(value: null, child: Text('None')),
                  ..._secondaryGenreOptions.map((g) => DropdownMenuItem(value: g.id, child: Text(g.name))),
                ],
                onChanged: (v) => setState(() => _secondaryGenreId = v),
              ),
            ],
            SizedBox(height: tokens.spaceMd),
            DropdownButtonFormField<String>(
              initialValue: _languageId,
              decoration: const InputDecoration(labelText: 'Language'),
              items: widget.initial.languages.map((l) => DropdownMenuItem(value: l.id, child: Text(l.name))).toList(),
              onChanged: (v) => setState(() => _languageId = v),
              validator: (v) => v == null ? 'Required' : null,
            ),
            SizedBox(height: tokens.spaceMd),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Release date'),
              subtitle: Text(_releaseDate != null ? _isoDate(_releaseDate!) : 'Not set'),
              trailing: const Icon(LucideIcons.calendar, size: UAIconSize.md),
              onTap: _pickReleaseDate,
            ),
            if (!widget.isAdminCreate) ...[
              Divider(height: tokens.spaceXl),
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
                controller: _productionHolderController,
                decoration: const InputDecoration(labelText: 'Production holder'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              SizedBox(height: tokens.spaceMd),
              TextFormField(
                controller: _productionYearController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Production year'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              SizedBox(height: tokens.spaceMd),
              TextFormField(
                controller: _upcController,
                decoration: const InputDecoration(labelText: 'UPC (optional, 12 digits)'),
              ),
            ],
            SizedBox(height: tokens.spaceSm),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Previously released'),
              value: _previouslyReleased,
              onChanged: (v) => setState(() => _previouslyReleased = v),
            ),
            SizedBox(height: tokens.spaceLg),
            UAButton.primary(
              label: widget.isAdminCreate ? 'Create release' : 'Save',
              isLoading: _busy,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
