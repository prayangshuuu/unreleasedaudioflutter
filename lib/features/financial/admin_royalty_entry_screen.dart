import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/widgets/widgets.dart';
import 'models/royalty_entry.dart';
import 'models/royalty_release.dart';
import 'repositories/royalty_repository.dart';

/// Per-track monthly royalty entry form for a single release
/// (`GET/POST /admin/financial/{create,store}/{releasePublicId}`).
///
/// Kept intentionally simple: a year selector and, per track, a compact
/// month-by-month grid of dollar + stream inputs.
class AdminRoyaltyEntryScreen extends ConsumerStatefulWidget {
  final String releasePublicId;

  const AdminRoyaltyEntryScreen({super.key, required this.releasePublicId});

  @override
  ConsumerState<AdminRoyaltyEntryScreen> createState() => _AdminRoyaltyEntryScreenState();
}

class _AdminRoyaltyEntryScreenState extends ConsumerState<AdminRoyaltyEntryScreen> {
  int? _year;
  RoyaltyEntryFormData? _formData;
  bool _loading = true;
  Object? _error;
  bool _saving = false;

  // trackId -> month -> controller
  final Map<String, Map<String, TextEditingController>> _dollarControllers = {};
  final Map<String, Map<String, TextEditingController>> _streamControllers = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final m in _dollarControllers.values) {
      for (final c in m.values) {
        c.dispose();
      }
    }
    for (final m in _streamControllers.values) {
      for (final c in m.values) {
        c.dispose();
      }
    }
    super.dispose();
  }

  Future<void> _load({int? year}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await ref.read(royaltyRepositoryProvider).entryForm(widget.releasePublicId, year: year);
      _dollarControllers.clear();
      _streamControllers.clear();
      final existingByTrack = {for (final e in data.existingEntries) e.trackId: e};

      for (final track in data.tracks) {
        final existing = existingByTrack[track.id];
        _dollarControllers[track.id] = {
          for (final m in kRoyaltyMonths)
            m: TextEditingController(text: _fmt(existing?.months[m])),
        };
        _streamControllers[track.id] = {
          for (final m in kRoyaltyMonths)
            m: TextEditingController(text: _fmtInt(existing?.streams[m])),
        };
      }

      if (!mounted) return;
      setState(() {
        _formData = data;
        _year = data.selectedYear;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  String _fmt(double? v) => (v == null || v == 0) ? '' : v.toString();
  String _fmtInt(int? v) => (v == null || v == 0) ? '' : v.toString();

  Future<void> _submit() async {
    final data = _formData;
    if (data == null) return;

    final royalties = <String, Map<String, Map<String, num>>>{};
    for (final track in data.tracks) {
      final dollars = <String, num>{};
      final streams = <String, num>{};
      for (final m in kRoyaltyMonths) {
        final dText = _dollarControllers[track.id]?[m]?.text.trim() ?? '';
        final sText = _streamControllers[track.id]?[m]?.text.trim() ?? '';
        if (dText.isNotEmpty) {
          final v = double.tryParse(dText);
          if (v != null) dollars[m] = v;
        }
        if (sText.isNotEmpty) {
          final v = int.tryParse(sText);
          if (v != null) streams[m] = v;
        }
      }
      if (dollars.isNotEmpty || streams.isNotEmpty) {
        royalties[track.id] = {'dollar': dollars, 'streams': streams};
      }
    }

    if (royalties.isEmpty) {
      showAppSnackBar(context, 'Enter at least one value before saving.', isError: true);
      return;
    }

    setState(() => _saving = true);
    try {
      await ref.read(royaltyRepositoryProvider).storeEntries(
            releasePublicId: widget.releasePublicId,
            year: _year ?? data.selectedYear,
            royalties: royalties,
          );
      if (mounted) {
        showAppSnackBar(context, 'Royalties saved.');
        Navigator.of(context).pop();
      }
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    return Scaffold(
      appBar: AppBar(
        title: Text(_formData?.releaseTitle ?? 'Royalty entry'),
        actions: [
          if (_formData != null)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: tokens.spaceSm),
              child: Center(
                child: DropdownButton<int>(
                  value: _year,
                  dropdownColor: Theme.of(context).colorScheme.surface,
                  underline: const SizedBox.shrink(),
                  items: [
                    for (final y in _formData!.years) DropdownMenuItem(value: y, child: Text('$y')),
                  ],
                  onChanged: (y) {
                    if (y == null) return;
                    setState(() => _year = y);
                    _load(year: y);
                  },
                ),
              ),
            ),
        ],
      ),
      body: _loading
          ? const LoadingState()
          : _error != null
              ? ErrorState(
                  message: _error is ApiException ? (_error as ApiException).message : 'Couldn\'t load this. Try again.',
                  onRetry: () => _load(year: _year),
                )
              : _buildForm(context, _formData!),
      bottomNavigationBar: _loading || _error != null
          ? null
          : SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
                child: UAButton.primary(label: 'Save royalties', onPressed: _submit, isLoading: _saving),
              ),
            ),
    );
  }

  Widget _buildForm(BuildContext context, RoyaltyEntryFormData data) {
    final tokens = context.ua;
    final textTheme = Theme.of(context).textTheme;

    if (data.tracks.isEmpty) {
      return const EmptyState(icon: LucideIcons.music, title: 'No tracks on this release yet.');
    }

    return ListView.separated(
      padding: EdgeInsets.fromLTRB(tokens.screenHorizontal, tokens.spaceBase, tokens.screenHorizontal, tokens.spaceXxxl + tokens.spaceXl),
      itemCount: data.tracks.length,
      separatorBuilder: (context, index) => SizedBox(height: tokens.spaceMd),
      itemBuilder: (context, index) {
        final track = data.tracks[index];
        return SectionCard(
          title: track.title,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Table(
              defaultColumnWidth: const FixedColumnWidth(76),
              children: [
                TableRow(children: [
                  for (final label in kRoyaltyMonthLabels)
                    Padding(
                      padding: EdgeInsets.all(tokens.spaceXs),
                      child: Text(label, style: textTheme.labelSmall, textAlign: TextAlign.center),
                    ),
                ]),
                TableRow(children: [
                  for (final m in kRoyaltyMonths)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: tokens.spaceXs, vertical: tokens.spaceXs),
                      child: TextField(
                        controller: _dollarControllers[track.id]![m],
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        textAlign: TextAlign.center,
                        decoration: const InputDecoration(prefixText: r'$', isDense: true),
                        style: textTheme.bodySmall,
                      ),
                    ),
                ]),
                TableRow(children: [
                  for (final m in kRoyaltyMonths)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: tokens.spaceXs, vertical: tokens.spaceXs),
                      child: TextField(
                        controller: _streamControllers[track.id]![m],
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        decoration: const InputDecoration(hintText: 'streams', isDense: true),
                        style: textTheme.bodySmall,
                      ),
                    ),
                ]),
              ],
            ),
          ),
        );
      },
    );
  }
}
