import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_exception.dart';
import '../../core/widgets/widgets.dart';
import 'release_models.dart';
import 'release_repository.dart';

/// Two-step UPC/URL → preview → confirm import flow.
class ReleaseTransferScreen extends ConsumerStatefulWidget {
  const ReleaseTransferScreen({super.key});

  @override
  ConsumerState<ReleaseTransferScreen> createState() => _ReleaseTransferScreenState();
}

class _ReleaseTransferScreenState extends ConsumerState<ReleaseTransferScreen> {
  final _inputController = TextEditingController();
  bool _busy = false;
  MappedReleaseModel? _preview;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  Future<void> _runPreview() async {
    final input = _inputController.text.trim();
    if (input.isEmpty) return;

    setState(() {
      _busy = true;
      _preview = null;
    });
    try {
      final mapped = await ref.read(releaseRepositoryProvider).transferPreview(input);
      if (!mounted) return;
      setState(() => _preview = mapped);
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirm() async {
    if (_preview == null) return;
    final confirmed = await confirmDialog(
      context,
      title: 'Import release',
      message: 'Create a draft release from "${_preview!.title}"? You can review and complete it afterward.',
      confirmLabel: 'Import',
      isDestructive: false,
    );
    if (!confirmed || !mounted) return;

    setState(() => _busy = true);
    try {
      final release = await ref.read(releaseRepositoryProvider).transferConfirm(_preview!);
      if (!mounted) return;
      if (release != null) {
        showAppSnackBar(context, 'Release imported successfully.');
        context.pushReplacement('/releases/${release.id}/edit');
      } else {
        showAppSnackBar(context, 'Import request sent — check your Releases list shortly.');
        context.pop();
      }
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Import Release')),
      body: AbsorbPointer(
        absorbing: _busy,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Paste a UPC, or a Spotify/Apple Music album link, to import the release as a new draft.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _inputController,
              decoration: const InputDecoration(labelText: 'UPC or album URL', hintText: 'e.g. 194399999999'),
            ),
            const SizedBox(height: 12),
            AppButton(label: 'Preview', isLoading: _busy && _preview == null, onPressed: _runPreview, icon: Icons.search),
            if (_preview != null) ...[
              const SizedBox(height: 24),
              _PreviewCard(preview: _preview!),
              const SizedBox(height: 16),
              AppButton(label: 'Import as draft', isLoading: _busy, onPressed: _confirm, icon: Icons.download_outlined),
            ],
          ],
        ),
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  final MappedReleaseModel preview;

  const _PreviewCard({required this.preview});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: preview.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (preview.artworkUrl != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(preview.artworkUrl!, height: 160, width: 160, fit: BoxFit.cover),
            ),
          const SizedBox(height: 12),
          LabeledValue(
            label: 'Artists',
            value: preview.artists.map(MappedReleaseModel.artistName).where((n) => n.isNotEmpty).join(', '),
          ),
          if (preview.label != null) LabeledValue(label: 'Label', value: preview.label!),
          if (preview.upc != null) LabeledValue(label: 'UPC', value: preview.upc!),
          LabeledValue(label: 'Source', value: preview.source),
          const SizedBox(height: 12),
          Text('Tracks (${preview.tracks.length})', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          ...preview.tracks.map((t) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    SizedBox(width: 28, child: Text('${t.trackNumber}.')),
                    Expanded(child: Text(t.title, maxLines: 1, overflow: TextOverflow.ellipsis)),
                    Text(t.durationFormatted, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
