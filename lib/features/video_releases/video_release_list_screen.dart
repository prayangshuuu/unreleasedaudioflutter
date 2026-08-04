import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_provider.dart';
import '../../core/widgets/widgets.dart';
import 'video_release_model.dart';
import 'video_release_repository.dart';

const _kStatusOptions = <String, String>{
  '': 'All statuses',
  'draft': 'Draft',
  'submitted': 'Submitted',
  'under_review': 'Under review',
  'processing': 'Processing',
  'approved': 'Approved',
  'live': 'Live',
  'rejected': 'Rejected',
  'sent_to_vevo': 'Sent to VEVO',
};

/// Admin-only listing of every video release on the platform. Video releases
/// are managed platform-wide by staff (`GET /video-releases` is an
/// admin-only endpoint) — customers work with their own release's video tab
/// via [VideoReleaseDetailScreen] instead.
class VideoReleaseListScreen extends ConsumerStatefulWidget {
  const VideoReleaseListScreen({super.key});

  @override
  ConsumerState<VideoReleaseListScreen> createState() => _VideoReleaseListScreenState();
}

class _VideoReleaseListScreenState extends ConsumerState<VideoReleaseListScreen> {
  final _listKey = GlobalKey<PaginatedListViewState<VideoReleaseModel>>();
  String _status = '';

  @override
  void initState() {
    super.initState();
    // The cached user (and its `isAdmin`/staff flag) is only refetched on
    // login or from the Profile screen — if platform staff just granted this
    // account the admin role, the local session won't know until it's
    // refreshed. Re-check on entry so a stale session self-heals instead of
    // permanently showing "Staff only" until the user manually logs out.
    Future.microtask(() => ref.read(authProvider.notifier).refreshUser());
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = ref.watch(authProviderUserOrThrow).isAdmin;

    if (!isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Video Releases')),
        body: const EmptyState(
          icon: Icons.lock_outline_rounded,
          title: 'Staff only',
          subtitle: 'Video releases are managed by platform staff. Manage your own video release from its release detail page.',
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Video Releases'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            tooltip: 'New video release',
            onPressed: () async {
              final created = await context.push<bool>('/video-releases/new');
              if (created == true) _listKey.currentState?.refresh();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: DropdownButtonFormField<String>(
              initialValue: _status,
              decoration: const InputDecoration(labelText: 'Status', isDense: true),
              items: [
                for (final entry in _kStatusOptions.entries)
                  DropdownMenuItem(value: entry.key, child: Text(entry.value)),
              ],
              onChanged: (v) {
                setState(() => _status = v ?? '');
                _listKey.currentState?.refresh();
              },
            ),
          ),
          Expanded(
            child: PaginatedListView<VideoReleaseModel>(
              key: _listKey,
              fetchPage: (page) => ref.read(videoReleaseRepositoryProvider).list(page: page, status: _status),
              emptyIcon: Icons.movie_creation_outlined,
              emptyTitle: 'No video releases',
              emptySubtitle: 'Video releases will show up here once created.',
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 20,
                crossAxisSpacing: 16,
                childAspectRatio: 0.72,
              ),
              itemBuilder: (context, release) => _VideoReleaseGridTile(
                release: release,
                subtitle: _subtitle(release),
                onTap: () => context.push('/video-releases/${release.id}'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _subtitle(VideoReleaseModel release) {
    final parts = <String>[];
    if (release.label != null) parts.add(release.label!);
    if (release.genre != null) parts.add(release.genre!);
    if (release.artists.isNotEmpty) parts.add(release.artists.map((a) => a.name).join(', '));
    return parts.isEmpty ? 'No details yet' : parts.join(' · ');
  }
}

class _VideoReleaseGridTile extends StatelessWidget {
  final VideoReleaseModel release;
  final String subtitle;
  final VoidCallback onTap;

  const _VideoReleaseGridTile({required this.release, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final thumbnailUrl = release.video?.thumbnailUrl;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: thumbnailUrl != null
                  ? Image.network(
                      thumbnailUrl,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) => progress == null
                          ? child
                          : ColoredBox(
                              color: theme.colorScheme.surfaceContainerHighest,
                              child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                            ),
                      errorBuilder: (context, error, stackTrace) => const _ThumbnailPlaceholder(),
                    )
                  : const _ThumbnailPlaceholder(),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            release.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
          ),
          const SizedBox(height: 4),
          StatusBadge(status: release.status),
        ],
      ),
    );
  }
}

class _ThumbnailPlaceholder extends StatelessWidget {
  const _ThumbnailPlaceholder();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Icon(
        Icons.movie_outlined,
        size: 36,
        color: Theme.of(context).colorScheme.onPrimaryContainer,
      ),
    );
  }
}
