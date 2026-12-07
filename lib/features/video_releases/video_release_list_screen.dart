import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/auth/auth_provider.dart';
import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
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
        appBar: AppBar(title: const Text('Video releases')),
        body: const EmptyState(
          icon: LucideIcons.lock,
          title: 'Staff only.',
          subtitle: 'Video releases are managed by staff. Edit yours from its release page.',
        ),
      );
    }

    final tokens = context.ua;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Video releases'),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.plus, size: UAIconSize.md),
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
            padding: EdgeInsets.only(left: tokens.screenHorizontal, top: tokens.spaceMd, right: tokens.screenHorizontal),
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
              emptyIcon: LucideIcons.film,
              emptyTitle: 'No video releases yet.',
              emptySubtitle: 'Video releases appear here once added.',
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: tokens.spaceLg,
                crossAxisSpacing: tokens.spaceBase,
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
    final tokens = context.ua;
    final textTheme = Theme.of(context).textTheme;
    final thumbnailUrl = release.video?.thumbnailUrl;

    return InkWell(
      borderRadius: BorderRadius.circular(tokens.radiusLg),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: UAPhoto(
              networkUrl: thumbnailUrl,
              semanticLabel: '${release.title} thumbnail',
              fallbackIcon: LucideIcons.film,
            ),
          ),
          SizedBox(height: tokens.spaceSm),
          Text(
            release.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleSmall,
          ),
          SizedBox(height: tokens.spaceXs / 2),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(color: tokens.mutedInk),
          ),
          SizedBox(height: tokens.spaceXs),
          StatusBadge(status: release.status),
        ],
      ),
    );
  }
}
