import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api/api_exception.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import 'artist_form_screen.dart';
import 'artist_model.dart';
import 'artist_repository.dart';

class ArtistDetailScreen extends ConsumerWidget {
  final String artistId;

  const ArtistDetailScreen({super.key, required this.artistId});

  Future<void> _edit(BuildContext context, WidgetRef ref, ArtistModel artist) async {
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => ArtistFormScreen(artist: artist)),
    );
    if (updated == true) {
      ref.invalidate(artistDetailProvider(artistId));
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Delete artist',
      message: 'This permanently removes the artist. Artists with active releases cannot be deleted.',
      confirmLabel: 'Delete',
    );
    if (!confirmed) return;

    try {
      await ref.read(artistRepositoryProvider).delete(artistId);
      if (context.mounted) {
        showAppSnackBar(context, 'Artist deleted.');
        Navigator.of(context).pop(true);
      }
    } on ApiException catch (e) {
      if (context.mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final artistAsync = ref.watch(artistDetailProvider(artistId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Artist'),
        actions: [
          artistAsync.maybeWhen(
            data: (artist) => IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _edit(context, ref, artist),
            ),
            orElse: () => const SizedBox.shrink(),
          ),
          IconButton(icon: const Icon(Icons.delete_outline_rounded), onPressed: () => _delete(context, ref)),
        ],
      ),
      body: AsyncValueView(
        value: artistAsync,
        onRetry: () => ref.invalidate(artistDetailProvider(artistId)),
        data: (artist) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    child: Text(
                      artist.displayName.isNotEmpty ? artist.displayName[0].toUpperCase() : '?',
                      style: const TextStyle(fontSize: 28),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(artist.displayName, style: Theme.of(context).textTheme.titleLarge),
                  if (artist.stageName != null && artist.stageName!.isNotEmpty && artist.stageName != artist.name)
                    Text(artist.name, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SectionCard(
              title: 'Overview',
              child: Column(
                children: [
                  LabeledValue(label: 'Type', value: artist.artistType == 'band' ? 'Band' : 'Solo artist'),
                  LabeledValue(label: 'Added', value: AppFormatters.date(artist.createdAt?.toIso8601String())),
                ],
              ),
            ),
            if (artist.bio != null && artist.bio!.isNotEmpty) ...[
              const SizedBox(height: 16),
              SectionCard(title: 'Bio', child: Text(artist.bio!)),
            ],
            if (!artist.socialLinks.isEmpty) ...[
              const SizedBox(height: 16),
              SectionCard(
                title: 'Social & streaming',
                child: Column(
                  children: [
                    if (artist.socialLinks.spotify != null)
                      _LinkRow(label: 'Spotify', url: artist.socialLinks.spotify!),
                    if (artist.socialLinks.appleMusic != null)
                      _LinkRow(label: 'Apple Music', url: artist.socialLinks.appleMusic!),
                    if (artist.socialLinks.x != null) _LinkRow(label: 'X', url: artist.socialLinks.x!),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  final String label;
  final String url;

  const _LinkRow({required this.label, required this.url});

  @override
  Widget build(BuildContext context) {
    return LabeledValue(
      label: label,
      valueWidget: InkWell(
        onTap: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
        child: Text(
          url,
          textAlign: TextAlign.right,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
