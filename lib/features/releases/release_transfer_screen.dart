import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/ua_tokens.dart';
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
        showAppSnackBar(context, 'Release imported.');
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
    final tokens = context.ua;
    return Scaffold(
      appBar: AppBar(title: const Text('Import release')),
      body: AbsorbPointer(
        absorbing: _busy,
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
          children: [
            Text(
              'Paste a UPC, or a Spotify or Apple Music link, to bring it in as a draft.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            SizedBox(height: tokens.spaceBase),
            UATextField(
              controller: _inputController,
              label: 'UPC or album URL',
              hintText: 'e.g. 194399999999',
            ),
            SizedBox(height: tokens.spaceMd),
            UAButton.primary(
              label: 'Preview',
              isLoading: _busy && _preview == null,
              onPressed: _runPreview,
              icon: LucideIcons.search,
            ),
            if (_preview != null) ...[
              SizedBox(height: tokens.spaceLg),
              _PreviewCard(preview: _preview!),
              SizedBox(height: tokens.spaceBase),
              UAButton.primary(
                label: 'Import as draft',
                isLoading: _busy,
                onPressed: _confirm,
                icon: LucideIcons.download,
              ),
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
    final tokens = context.ua;
    return SectionCard(
      title: preview.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (preview.artworkUrl != null)
            UAPhoto(
              networkUrl: preview.artworkUrl,
              semanticLabel: '${preview.title} artwork',
              height: 160,
              width: 160,
              radius: tokens.radiusMd,
            ),
          SizedBox(height: tokens.spaceMd),
          LabeledValue(
            label: 'Artists',
            value: preview.artists.map(MappedReleaseModel.artistName).where((n) => n.isNotEmpty).join(', '),
          ),
          if (preview.label != null) LabeledValue(label: 'Label', value: preview.label!),
          if (preview.upc != null) LabeledValue(label: 'UPC', value: preview.upc!),
          LabeledValue(label: 'Source', value: preview.source),
          SizedBox(height: tokens.spaceMd),
          Text('Tracks (${preview.tracks.length})', style: Theme.of(context).textTheme.titleSmall),
          SizedBox(height: tokens.spaceSm),
          ...preview.tracks.map((t) => Padding(
                padding: EdgeInsets.symmetric(vertical: tokens.spaceXs),
                child: Row(
                  children: [
                    SizedBox(width: tokens.spaceXl, child: Text('${t.trackNumber}.')),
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
