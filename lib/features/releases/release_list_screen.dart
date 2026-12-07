import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/auth/auth_provider.dart';
import '../../core/router/route_names.dart';
import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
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
              emptyIcon: LucideIcons.disc3,
              emptyTitle: _status != null ? 'No $_status releases.' : 'No releases yet.',
              emptySubtitle: user.isAdmin ? null : 'Tap New release to start your first demo.',
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: context.ua.spaceLg,
                crossAxisSpacing: context.ua.spaceBase,
                childAspectRatio: 0.62,
              ),
              itemBuilder: (context, release) => _ReleaseGridTile(release: release),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(Routes.releaseCreate),
        icon: const Icon(LucideIcons.plus, size: UAIconSize.md),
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
    final tokens = context.ua;
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceSm),
        itemCount: _statuses.length,
        separatorBuilder: (_, _) => SizedBox(width: tokens.spaceSm),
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
    final tokens = context.ua;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      borderRadius: BorderRadius.circular(tokens.radiusLg),
      onTap: () => context.push(release.isVideo ? '/video-releases/${release.id}' : '/releases/${release.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: UAPhoto(
              networkUrl: release.artworkUrl,
              semanticLabel: '${release.title} artwork',
              fallbackIcon: release.isVideo ? LucideIcons.film : LucideIcons.disc3,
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
            [
              release.isVideo ? 'Video' : release.displayType,
              if (release.releaseDate != null) AppFormatters.date(release.releaseDate),
            ].join(' · '),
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
