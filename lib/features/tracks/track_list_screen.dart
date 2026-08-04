import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/widgets.dart';
import 'track_models.dart';
import 'track_repository.dart';

/// `Routes.tracks` screen — a flat, catalog-wide view of tracks. Honors an
/// optional `?release=` query param filter (also used when the release
/// detail's Tracks tab wants a "view all" link, if ever needed).
class TrackListScreen extends ConsumerWidget {
  final String? initialReleaseId;

  const TrackListScreen({super.key, this.initialReleaseId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: PaginatedListView<TrackModel>(
        fetchPage: (page) => ref.read(trackRepositoryProvider).list(page: page, releaseId: initialReleaseId),
        emptyIcon: Icons.music_note_outlined,
        emptyTitle: 'No tracks yet',
        itemBuilder: (context, track) => Card(
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.music_note_outlined)),
            title: Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(track.primaryArtistName.isNotEmpty ? track.primaryArtistName : (track.isrc ?? 'No ISRC yet')),
            trailing: track.explicit ? const Icon(Icons.explicit_outlined, size: 18) : null,
            onTap: () => context.push('/tracks/${track.id}'),
          ),
        ),
      ),
    );
  }
}
