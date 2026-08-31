import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_provider.dart';
import '../../core/router/route_names.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import 'dashboard_repository.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProviderUserOrThrow);
    final summaryAsync = ref.watch(dashboardSummaryProvider);

    return RefreshIndicator(
      onRefresh: () => ref.refresh(dashboardSummaryProvider.future),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _DashboardHeader(firstName: user.name.split(' ').first, isAdmin: user.isAdmin),
          const SizedBox(height: 20),
          AsyncValueView(
            value: summaryAsync,
            onRetry: () => ref.invalidate(dashboardSummaryProvider),
            data: (summary) => user.isAdmin
                ? _AdminOverview(summary: summary)
                : _CustomerOverview(summary: summary),
          ),
          const SizedBox(height: 24),
          const _SectionHeader(title: 'Quick actions'),
          const SizedBox(height: 12),
          _QuickActions(isAdmin: user.isAdmin),
        ],
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  final String firstName;
  final bool isAdmin;

  const _DashboardHeader({required this.firstName, required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Welcome back, $firstName', style: theme.textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          isAdmin ? 'Platform overview' : 'Here\'s how your catalog is doing',
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline),
        ),
      ],
    );
  }
}

/// Shared title (+ optional "View all") row for dashboard sections, so every
/// section heading reads consistently.
class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onViewAll;

  const _SectionHeader({required this.title, this.onViewAll});

  @override
  Widget build(BuildContext context) {
    final titleText = Text(title, style: Theme.of(context).textTheme.titleMedium);
    if (onViewAll == null) return titleText;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        titleText,
        TextButton(onPressed: onViewAll, child: const Text('View all')),
      ],
    );
  }
}

class _CustomerOverview extends StatelessWidget {
  final DashboardSummary summary;

  const _CustomerOverview({required this.summary});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.4,
          children: [
            StatTile(
              label: 'Withdrawable balance',
              value: AppFormatters.currency(summary.withdrawableBalance),
              icon: Icons.account_balance_wallet_rounded,
              onTap: () => context.push(Routes.financial),
            ),
            StatTile(
              label: 'Total accumulated',
              value: AppFormatters.currency(summary.totalAccumulated),
              icon: Icons.trending_up_rounded,
              color: const Color(0xFF2ECC71),
              onTap: () => context.push(Routes.financial),
            ),
            StatTile(
              label: 'Pending withdrawals',
              value: AppFormatters.currency(summary.pendingWithdrawals),
              icon: Icons.hourglass_top_rounded,
              color: const Color(0xFFF39C12),
              onTap: () => context.push(Routes.financial),
            ),
            StatTile(
              label: 'Unread notifications',
              value: '${summary.unreadNotifications}',
              icon: Icons.notifications_active_rounded,
              color: const Color(0xFF3498DB),
              onTap: () => context.push(Routes.notifications),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _ReleaseGridSection(
          title: 'Recent releases',
          releases: summary.recentReleases,
          emptyTitle: 'No releases yet',
          onViewAll: () => context.push(Routes.releases),
        ),
      ],
    );
  }
}

class _AdminOverview extends StatelessWidget {
  final DashboardSummary summary;

  const _AdminOverview({required this.summary});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.4,
          children: [
            StatTile(
              label: 'Releases awaiting approval',
              value: '${summary.pendingApprovalsCount ?? 0}',
              icon: Icons.fact_check_outlined,
              color: const Color(0xFFF39C12),
              onTap: () => context.push('${Routes.releases}?status=submitted'),
            ),
            StatTile(
              label: 'YTD earnings',
              value: AppFormatters.compactCurrency(summary.yearToDateEarnings),
              icon: Icons.attach_money_rounded,
              color: const Color(0xFF2ECC71),
              onTap: () => context.push(Routes.adminRoyalties),
            ),
            StatTile(
              label: 'YTD streams',
              value: AppFormatters.number(summary.yearToDateStreams),
              icon: Icons.graphic_eq_rounded,
              onTap: () => context.push(Routes.adminRoyalties),
            ),
            StatTile(
              label: 'Unread notifications',
              value: '${summary.unreadNotifications}',
              icon: Icons.notifications_active_rounded,
              color: const Color(0xFF3498DB),
              onTap: () => context.push(Routes.notifications),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _ReleaseGridSection(
          title: 'Awaiting approval',
          releases: summary.recentReleases,
          emptyTitle: 'Nothing awaiting approval',
          onViewAll: () => context.push('${Routes.releases}?status=submitted'),
        ),
      ],
    );
  }
}

/// Shared "release thumbnails" grid used by both the customer ("Recent
/// releases") and admin ("Awaiting approval") dashboard overviews. Operates
/// on the raw summary maps (`artwork_url`/`title`/`release_date`/`status`/
/// `content_type`/`id`|`public_id`) rather than [ReleaseModel] since the
/// dashboard summary endpoint returns a lightweight subset, not the full
/// release resource.
class _ReleaseGridSection extends StatelessWidget {
  final String title;
  final List<Map<String, dynamic>> releases;
  final String emptyTitle;
  final VoidCallback onViewAll;

  const _ReleaseGridSection({
    required this.title,
    required this.releases,
    required this.emptyTitle,
    required this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(title: title, onViewAll: onViewAll),
        if (releases.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: EmptyState(icon: Icons.album_outlined, title: emptyTitle),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.only(top: 12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 20,
              crossAxisSpacing: 16,
              childAspectRatio: 0.62,
            ),
            itemCount: releases.length,
            itemBuilder: (context, index) => _DashboardReleaseTile(release: releases[index]),
          ),
      ],
    );
  }
}

class _DashboardReleaseTile extends StatelessWidget {
  final Map<String, dynamic> release;

  const _DashboardReleaseTile({required this.release});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final artworkUrl = release['artwork_url']?.toString();
    final isVideo = release['content_type'] == 'video';

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        final id = release['public_id'] ?? release['id'];
        context.push(isVideo ? '/video-releases/$id' : '/releases/$id');
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: artworkUrl != null
                  ? Image.network(
                      artworkUrl,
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
                      errorBuilder: (context, error, stackTrace) => _DashboardArtworkPlaceholder(isVideo: isVideo),
                    )
                  : _DashboardArtworkPlaceholder(isVideo: isVideo),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            release['title']?.toString() ?? 'Untitled',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            AppFormatters.date(release['release_date']?.toString()),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
          ),
          const SizedBox(height: 4),
          StatusBadge(status: release['status']?.toString() ?? 'draft'),
        ],
      ),
    );
  }
}

class _DashboardArtworkPlaceholder extends StatelessWidget {
  final bool isVideo;

  const _DashboardArtworkPlaceholder({required this.isVideo});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Icon(
        isVideo ? Icons.movie_outlined : Icons.album_outlined,
        size: 36,
        color: Theme.of(context).colorScheme.onPrimaryContainer,
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  final bool isAdmin;

  const _QuickActions({required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    final actions = isAdmin
        ? [
            ('Approval queue', Icons.fact_check_outlined, '${Routes.releases}?status=submitted'),
            ('Users', Icons.group_outlined, Routes.adminUsers),
            ('Support tickets', Icons.support_agent_rounded, Routes.tickets),
            ('System settings', Icons.settings_outlined, Routes.adminSettings),
          ]
        : [
            ('New release', Icons.add_circle_outline_rounded, Routes.releaseCreate),
            ('My artists', Icons.mic_external_on_outlined, Routes.artists),
            ('Smart links', Icons.link_rounded, Routes.smartLinks),
            ('Support', Icons.support_agent_rounded, Routes.tickets),
          ];

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final (label, icon, route) in actions)
          ActionChip(
            avatar: Icon(icon, size: 18),
            label: Text(label),
            onPressed: () => context.push(route),
          ),
      ],
    );
  }
}
