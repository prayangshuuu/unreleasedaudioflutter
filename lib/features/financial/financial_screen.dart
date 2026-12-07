import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/api/api_providers.dart';
import '../../core/auth/auth_provider.dart';
import '../../core/router/route_names.dart';
import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/utils/file_download_helper.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import 'financial_route_paths.dart';
import 'models/royalty_entry.dart';
import 'repositories/financial_repository.dart';
import 'repositories/royalty_repository.dart';
import 'widgets/royalty_analytics_chart.dart';

/// Top-level `Routes.financial` tab.
class FinancialScreen extends ConsumerWidget {
  const FinancialScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProviderUserOrThrow);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Financial'),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.receiptText, size: UAIconSize.md),
            tooltip: 'Invoices',
            onPressed: () => context.push(Routes.invoices),
          ),
        ],
      ),
      body: user.isAdmin ? const _AdminFinancialBody() : const _CustomerFinancialBody(),
    );
  }
}

class _CustomerFinancialBody extends ConsumerWidget {
  const _CustomerFinancialBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balanceAsync = ref.watch(financialBalanceProvider);
    final analyticsAsync = ref.watch(financialAnalyticsProvider);
    final repo = ref.watch(financialRepositoryProvider);
    final tokens = context.ua;
    final textTheme = Theme.of(context).textTheme;

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(financialBalanceProvider);
        ref.invalidate(financialAnalyticsProvider);
      },
      child: ListView(
        padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
        children: [
          AsyncValueView(
            value: balanceAsync,
            onRetry: () => ref.invalidate(financialBalanceProvider),
            data: (balance) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: tokens.spaceMd,
                  crossAxisSpacing: tokens.spaceMd,
                  childAspectRatio: 1.2,
                  children: [
                    StatTile(
                      label: 'Withdrawable balance',
                      value: AppFormatters.currency(balance.withdrawableBalance),
                      icon: LucideIcons.wallet,
                    ),
                    StatTile(
                      label: 'Total earned',
                      value: AppFormatters.currency(balance.totalAccumulated),
                      icon: LucideIcons.trendingUp,
                    ),
                    StatTile(
                      label: 'Pending payouts',
                      value: AppFormatters.currency(balance.pendingWithdrawals),
                      icon: LucideIcons.clock,
                    ),
                    StatTile(
                      label: 'Payout methods',
                      value: '${balance.payoutMethods.length}',
                      icon: LucideIcons.creditCard,
                    ),
                  ],
                ),
                SizedBox(height: tokens.spaceBase),
                UAButton.primary(
                  label: 'Withdraw funds',
                  icon: LucideIcons.arrowUpRight,
                  onPressed: balance.withdrawableBalance > 0 || balance.payoutMethods.isEmpty
                      ? () => context.push(FinancialRoutePaths.withdraw)
                      : null,
                ),
                if (balance.withdrawals.isNotEmpty) ...[
                  SizedBox(height: tokens.spaceLg),
                  Text('Recent payouts', style: textTheme.titleMedium),
                  SizedBox(height: tokens.spaceSm),
                  ...balance.withdrawals.take(5).map((w) => Card(
                        child: ListTile(
                          title: Text(AppFormatters.currency(w.amount)),
                          subtitle: Text(AppFormatters.date(w.createdAt)),
                          trailing: StatusBadge(status: w.status),
                        ),
                      )),
                ],
              ],
            ),
          ),
          SizedBox(height: tokens.spaceLg),
          Text('Analytics', style: textTheme.titleMedium),
          SizedBox(height: tokens.spaceSm),
          SectionCard(
            child: AsyncValueView(
              value: analyticsAsync,
              onRetry: () => ref.invalidate(financialAnalyticsProvider),
              data: (analytics) => RoyaltyAnalyticsChart(analytics: analytics),
            ),
          ),
          SizedBox(height: tokens.spaceLg),
          Text('Royalty statement', style: textTheme.titleMedium),
          SizedBox(height: tokens.spaceSm),
          SizedBox(
            height: 420,
            child: PaginatedListView<RoyaltyEntry>(
              fetchPage: (page) => repo.statement(page: page),
              emptyIcon: LucideIcons.receiptText,
              emptyTitle: 'No statement entries yet.',
              itemBuilder: (context, entry) => Card(
                child: ListTile(
                  title: Text(entry.release?.name ?? 'Release'),
                  subtitle: Text('${entry.track?.name ?? 'Track'} · ${entry.year}'),
                  trailing: Text(
                    AppFormatters.currency(entry.total),
                    style: textTheme.titleSmall,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: tokens.spaceMd),
          Row(
            children: [
              Expanded(
                child: UAButton.ghost(
                  label: 'Download CSV',
                  icon: LucideIcons.fileSpreadsheet,
                  onPressed: () => downloadAndOpen(
                    context,
                    client: ref.read(apiClientProvider),
                    path: '/financial/download-statement',
                    fileName: 'royalty_statement.csv',
                  ),
                ),
              ),
              SizedBox(width: tokens.spaceMd),
              Expanded(
                child: UAButton.ghost(
                  label: 'Download PDF',
                  icon: LucideIcons.fileText,
                  onPressed: () => downloadAndOpen(
                    context,
                    client: ref.read(apiClientProvider),
                    path: '/financial/download-statement-pdf',
                    fileName: 'royalty_statement.pdf',
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: tokens.spaceLg),
          Text('Billing', style: textTheme.titleMedium),
          SizedBox(height: tokens.spaceSm),
          Wrap(
            spacing: tokens.spaceSm,
            runSpacing: tokens.spaceSm,
            children: [
              ActionChip(
                avatar: const Icon(LucideIcons.receiptText, size: UAIconSize.sm),
                label: const Text('Invoices'),
                onPressed: () => context.push(Routes.invoices),
              ),
              ActionChip(
                avatar: const Icon(LucideIcons.idCard, size: UAIconSize.sm),
                label: const Text('Billing profile'),
                onPressed: () => context.push(Routes.billing),
              ),
              ActionChip(
                avatar: const Icon(LucideIcons.fileText, size: UAIconSize.sm),
                label: const Text('Tax information'),
                onPressed: () => context.push(Routes.taxInfo),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AdminFinancialBody extends ConsumerWidget {
  const _AdminFinancialBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsAsync = ref.watch(platformAnalyticsProvider);
    final tokens = context.ua;
    final textTheme = Theme.of(context).textTheme;

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(platformAnalyticsProvider),
      child: ListView(
        padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
        children: [
          Text('Platform overview', style: textTheme.titleMedium),
          SizedBox(height: tokens.spaceSm),
          SectionCard(
            child: AsyncValueView(
              value: analyticsAsync,
              onRetry: () => ref.invalidate(platformAnalyticsProvider),
              data: (analytics) => RoyaltyAnalyticsChart(analytics: analytics),
            ),
          ),
          SizedBox(height: tokens.spaceLg),
          Text('Manage', style: textTheme.titleMedium),
          SizedBox(height: tokens.spaceMd),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: tokens.spaceMd,
            crossAxisSpacing: tokens.spaceMd,
            childAspectRatio: 1.6,
            children: [
              _ManageTile(
                icon: LucideIcons.filePenLine,
                label: 'Royalty entry',
                onTap: () => context.push(Routes.adminRoyalties),
              ),
              _ManageTile(
                icon: LucideIcons.handCoins,
                label: 'Withdrawals queue',
                onTap: () => context.push(FinancialRoutePaths.adminWithdrawals),
              ),
              _ManageTile(
                icon: LucideIcons.receiptText,
                label: 'Invoices',
                onTap: () => context.push(Routes.invoices),
              ),
              _ManageTile(
                icon: LucideIcons.banknote,
                label: 'Payments',
                onTap: () => context.push(Routes.adminPayments),
              ),
              _ManageTile(
                icon: LucideIcons.repeat,
                label: 'Subscriptions',
                onTap: () => context.push(Routes.adminSubscriptions),
              ),
              _ManageTile(
                icon: LucideIcons.tag,
                label: 'Coupons',
                onTap: () => context.push(Routes.adminCoupons),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ManageTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ManageTile({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    final textTheme = Theme.of(context).textTheme;
    return UACard(
      padding: EdgeInsets.all(tokens.spaceBase),
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: UAIconSize.md, color: tokens.ink),
          SizedBox(width: tokens.spaceMd),
          Expanded(
            child: Text(
              label,
              style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
