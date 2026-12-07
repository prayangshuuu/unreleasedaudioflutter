import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/widgets/widgets.dart';
import 'track_models.dart';
import 'track_repository.dart';

/// `Routes.tracks` screen — a flat, catalog-wide view of tracks.
class TrackListScreen extends ConsumerWidget {
  final String? initialReleaseId;

  const TrackListScreen({super.key, this.initialReleaseId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.ua;
    return Scaffold(
      appBar: AppBar(title: const Text('Tracks')),
      body: PaginatedListView<TrackModel>(
        fetchPage: (page) => ref.read(trackRepositoryProvider).list(page: page, releaseId: initialReleaseId),
        emptyIcon: LucideIcons.music,
        emptyTitle: 'No tracks yet.',
        itemBuilder: (context, track) => Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: tokens.coral20,
              foregroundColor: tokens.jet,
              child: const Icon(LucideIcons.music, size: UAIconSize.sm),
            ),
            title: Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(track.primaryArtistName.isNotEmpty ? track.primaryArtistName : (track.isrc ?? 'No ISRC yet')),
            trailing: track.explicit ? const UATag(text: 'Explicit', variant: UATagVariant.outline) : null,
            onTap: () => context.push('/tracks/${track.id}'),
          ),
        ),
      ),
    );
  }
}
