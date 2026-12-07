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
import 'dashboard_repository.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProviderUserOrThrow);
    final summaryAsync = ref.watch(dashboardSummaryProvider);
    final tokens = context.ua;

    return RefreshIndicator(
      onRefresh: () => ref.refresh(dashboardSummaryProvider.future),
      child: ListView(
        padding: EdgeInsets.symmetric(
          horizontal: tokens.screenHorizontal,
          vertical: tokens.spaceBase,
        ),
        children: [
          _DashboardHeader(firstName: user.name.split(' ').first, isAdmin: user.isAdmin),
          SizedBox(height: tokens.spaceLg),
          AsyncValueView(
            value: summaryAsync,
            onRetry: () => ref.invalidate(dashboardSummaryProvider),
            data: (summary) => user.isAdmin
                ? _AdminOverview(summary: summary)
                : _CustomerOverview(summary: summary),
          ),
          SizedBox(height: tokens.spaceLg),
          const _SectionHeader(title: 'Quick actions'),
          SizedBox(height: tokens.spaceMd),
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
    final tokens = context.ua;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Hey $firstName.', style: textTheme.headlineMedium),
        SizedBox(height: tokens.spaceXs),
        Text(
          isAdmin ? 'Here is what is waiting on the desk.' : 'Your catalog at a glance.',
          style: textTheme.bodyMedium?.copyWith(color: tokens.mutedInk),
        ),
      ],
    );
  }
}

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
    final tokens = context.ua;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: tokens.spaceMd,
          crossAxisSpacing: tokens.spaceMd,
          childAspectRatio: 1.15,
          children: [
            StatTile(
              label: 'Withdrawable balance',
              value: AppFormatters.currency(summary.withdrawableBalance),
              icon: LucideIcons.wallet,
              onTap: () => context.push(Routes.financial),
            ),
            StatTile(
              label: 'Total earned',
              value: AppFormatters.currency(summary.totalAccumulated),
              icon: LucideIcons.trendingUp,
              onTap: () => context.push(Routes.financial),
            ),
            StatTile(
              label: 'Pending payouts',
              value: AppFormatters.currency(summary.pendingWithdrawals),
              icon: LucideIcons.clock,
              onTap: () => context.push(Routes.financial),
            ),
            StatTile(
              label: 'Unread alerts',
              value: '${summary.unreadNotifications}',
              icon: LucideIcons.bell,
              onTap: () => context.push(Routes.notifications),
            ),
          ],
        ),
        SizedBox(height: tokens.spaceLg),
        _ReleaseGridSection(
          title: 'Recent releases',
          releases: summary.recentReleases,
          emptyTitle: 'No releases yet. Start your first one.',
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
    final tokens = context.ua;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: tokens.spaceMd,
          crossAxisSpacing: tokens.spaceMd,
          childAspectRatio: 1.15,
          children: [
            StatTile(
              label: 'Awaiting approval',
              value: '${summary.pendingApprovalsCount ?? 0}',
              icon: LucideIcons.checkCheck,
              onTap: () => context.push('${Routes.releases}?status=submitted'),
            ),
            StatTile(
              label: 'Year-to-date earnings',
              value: AppFormatters.compactCurrency(summary.yearToDateEarnings),
              icon: LucideIcons.dollarSign,
              onTap: () => context.push(Routes.adminRoyalties),
            ),
            StatTile(
              label: 'Year-to-date streams',
              value: AppFormatters.number(summary.yearToDateStreams),
              icon: LucideIcons.audioWaveform,
              onTap: () => context.push(Routes.adminRoyalties),
            ),
            StatTile(
              label: 'Unread alerts',
              value: '${summary.unreadNotifications}',
              icon: LucideIcons.bell,
              onTap: () => context.push(Routes.notifications),
            ),
          ],
        ),
        SizedBox(height: tokens.spaceLg),
        _ReleaseGridSection(
          title: 'Awaiting approval',
          releases: summary.recentReleases,
          emptyTitle: 'Nothing waiting for review.',
          onViewAll: () => context.push('${Routes.releases}?status=submitted'),
        ),
      ],
    );
  }
}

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
    final tokens = context.ua;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(title: title, onViewAll: onViewAll),
        if (releases.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: tokens.spaceBase),
            child: EmptyState(icon: LucideIcons.disc3, title: emptyTitle),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.only(top: tokens.spaceMd),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: tokens.spaceLg,
              crossAxisSpacing: tokens.spaceBase,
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
    final tokens = context.ua;
    final textTheme = Theme.of(context).textTheme;
    final artworkUrl = release['artwork_url']?.toString();
    final isVideo = release['content_type'] == 'video';
    final title = release['title']?.toString() ?? 'Untitled';

    return InkWell(
      borderRadius: BorderRadius.circular(tokens.radiusLg),
      onTap: () {
        final id = release['public_id'] ?? release['id'];
        context.push(isVideo ? '/video-releases/$id' : '/releases/$id');
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: UAPhoto(
              networkUrl: artworkUrl,
              semanticLabel: '$title artwork',
              fallbackIcon: isVideo ? LucideIcons.film : LucideIcons.disc3,
            ),
          ),
          SizedBox(height: tokens.spaceSm),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleSmall,
          ),
          SizedBox(height: tokens.spaceXs / 2),
          Text(
            AppFormatters.date(release['release_date']?.toString()),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(color: tokens.mutedInk),
          ),
          SizedBox(height: tokens.spaceXs),
          StatusBadge(status: release['status']?.toString() ?? 'draft'),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  final bool isAdmin;

  const _QuickActions({required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    final actions = isAdmin
        ? [
            ('Approval queue', LucideIcons.checkCheck, '${Routes.releases}?status=submitted'),
            ('Users', LucideIcons.users, Routes.adminUsers),
            ('Support tickets', LucideIcons.lifeBuoy, Routes.tickets),
            ('System settings', LucideIcons.settings, Routes.adminSettings),
          ]
        : [
            ('New release', LucideIcons.plus, Routes.releaseCreate),
            ('My artists', LucideIcons.mic, Routes.artists),
            ('Smart links', LucideIcons.link, Routes.smartLinks),
            ('Support', LucideIcons.lifeBuoy, Routes.tickets),
          ];

    return Wrap(
      spacing: tokens.spaceSm,
      runSpacing: tokens.spaceSm,
      children: [
        for (final (label, icon, route) in actions)
          ActionChip(
            avatar: Icon(icon, size: UAIconSize.sm),
            label: Text(label),
            onPressed: () => context.push(route),
          ),
      ],
    );
  }
}
