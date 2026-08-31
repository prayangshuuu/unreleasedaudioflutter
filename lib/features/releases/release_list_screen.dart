import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_provider.dart';
import '../../core/router/route_names.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import 'release_models.dart';
import 'release_repository.dart';

/// `Routes.releases` screen. Honors an initial `?status=` query param (the
/// dashboard's admin "approval queue" quick action links here with
/// `?status=submitted`) and, for admins, lets the filter be changed via chips.
class ReleaseListScreen extends ConsumerStatefulWidget {
  final String? initialStatus;

  const ReleaseListScreen({super.key, this.initialStatus});

  @override
  ConsumerState<ReleaseListScreen> createState() => _ReleaseListScreenState();
}

class _ReleaseListScreenState extends ConsumerState<ReleaseListScreen> {
  final _listKey = GlobalKey<PaginatedListViewState<ReleaseModel>>();
  late String? _status = widget.initialStatus;

  void _setStatus(String? status) {
    setState(() => _status = status);
    _listKey.currentState?.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProviderUserOrThrow);

    return Scaffold(
      body: Column(
        children: [
          if (user.isAdmin) _StatusFilterRow(selected: _status, onChanged: _setStatus),
          Expanded(
            child: PaginatedListView<ReleaseModel>(
              key: _listKey,
              fetchPage: (page) => ref.read(releaseRepositoryProvider).list(page: page, status: _status),
              emptyIcon: Icons.album_outlined,
              emptyTitle: _status != null ? 'No $_status releases' : 'No releases yet',
              emptySubtitle: user.isAdmin ? null : 'Tap the + button to create your first release.',
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 20,
                crossAxisSpacing: 16,
                childAspectRatio: 0.62,
              ),
              itemBuilder: (context, release) => _ReleaseGridTile(release: release),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(Routes.releaseCreate),
        icon: const Icon(Icons.add),
        label: const Text('New release'),
      ),
    );
  }
}

class _StatusFilterRow extends StatelessWidget {
  final String? selected;
  final ValueChanged<String?> onChanged;

  const _StatusFilterRow({required this.selected, required this.onChanged});

  static const _statuses = [null, 'draft', 'submitted', 'approved', 'live', 'rejected', 'takedown'];

  static String _humanize(String value) =>
      value.split('_').map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}').join(' ');

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: _statuses.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final status = _statuses[index];
          return ChoiceChip(
            label: Text(status == null ? 'All' : _humanize(status)),
            selected: selected == status,
            onSelected: (_) => onChanged(status),
          );
        },
      ),
    );
  }
}

class _ReleaseGridTile extends StatelessWidget {
  final ReleaseModel release;

  const _ReleaseGridTile({required this.release});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => context.push(release.isVideo ? '/video-releases/${release.id}' : '/releases/${release.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: release.artworkUrl != null
                  ? Image.network(
                      release.artworkUrl!,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) => progress == null
                          ? child
                          : ColoredBox(
                              color: theme.colorScheme.surfaceContainerHighest,
                              child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                            ),
                      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) => wasSynchronouslyLoaded
                          ? child
                          : AnimatedOpacity(
                              opacity: frame == null ? 0 : 1,
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeOut,
                              child: child,
                            ),
                      errorBuilder: (context, error, stackTrace) => _ArtworkPlaceholder(release: release),
                    )
                  : _ArtworkPlaceholder(release: release),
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
            [
              release.isVideo ? 'Video' : release.displayType,
              if (release.releaseDate != null) AppFormatters.date(release.releaseDate),
            ].join(' · '),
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

class _ArtworkPlaceholder extends StatelessWidget {
  final ReleaseModel release;

  const _ArtworkPlaceholder({required this.release});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Icon(
        release.isVideo ? Icons.movie_outlined : Icons.album_outlined,
        size: 36,
        color: Theme.of(context).colorScheme.onPrimaryContainer,
      ),
    );
  }
}
