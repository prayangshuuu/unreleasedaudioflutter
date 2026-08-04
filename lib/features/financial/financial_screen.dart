import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_providers.dart';
import '../../core/auth/auth_provider.dart';
import '../../core/router/route_names.dart';
import '../../core/utils/file_download_helper.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import 'financial_route_paths.dart';
import 'models/royalty_entry.dart';
import 'repositories/financial_repository.dart';
import 'repositories/royalty_repository.dart';
import 'widgets/royalty_analytics_chart.dart';

/// Top-level `Routes.financial` tab. Role-branches like `DashboardScreen`
/// does: creator balance/statement/withdraw for customers, quick links +
/// platform analytics for admins.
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
            icon: const Icon(Icons.receipt_long_outlined),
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

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(financialBalanceProvider);
        ref.invalidate(financialAnalyticsProvider);
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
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
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.5,
                  children: [
                    StatTile(
                      label: 'Withdrawable balance',
                      value: AppFormatters.currency(balance.withdrawableBalance),
                      icon: Icons.account_balance_wallet_rounded,
                    ),
                    StatTile(
                      label: 'Total accumulated',
                      value: AppFormatters.currency(balance.totalAccumulated),
                      icon: Icons.trending_up_rounded,
                      color: const Color(0xFF2ECC71),
                    ),
                    StatTile(
                      label: 'Pending withdrawals',
                      value: AppFormatters.currency(balance.pendingWithdrawals),
                      icon: Icons.hourglass_top_rounded,
                      color: const Color(0xFFF39C12),
                    ),
                    StatTile(
                      label: 'Payout methods',
                      value: '${balance.payoutMethods.length}',
                      icon: Icons.credit_card_rounded,
                      color: const Color(0xFF3498DB),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AppButton(
                  label: 'Withdraw funds',
                  icon: Icons.arrow_circle_up_rounded,
                  onPressed: balance.withdrawableBalance > 0 || balance.payoutMethods.isEmpty
                      ? () => context.push(FinancialRoutePaths.withdraw)
                      : null,
                ),
                if (balance.withdrawals.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text('Recent withdrawals', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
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
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Analytics', style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: 8),
          SectionCard(
            child: AsyncValueView(
              value: analyticsAsync,
              onRetry: () => ref.invalidate(financialAnalyticsProvider),
              data: (analytics) => RoyaltyAnalyticsChart(analytics: analytics),
            ),
          ),
          const SizedBox(height: 20),
          Text('Royalty statement', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SizedBox(
            height: 420,
            child: PaginatedListView<RoyaltyEntry>(
              fetchPage: (page) => repo.statement(page: page),
              emptyIcon: Icons.receipt_long_outlined,
              emptyTitle: 'No statement entries yet',
              itemBuilder: (context, entry) => Card(
                child: ListTile(
                  title: Text(entry.release?.name ?? 'Release'),
                  subtitle: Text('${entry.track?.name ?? 'Track'} · ${entry.year}'),
                  trailing: Text(
                    AppFormatters.currency(entry.total),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: AppOutlinedButton(
                  label: 'Download CSV',
                  icon: Icons.table_chart_outlined,
                  onPressed: () => downloadAndOpen(
                    context,
                    client: ref.read(apiClientProvider),
                    path: '/financial/download-statement',
                    fileName: 'royalty_statement.csv',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppOutlinedButton(
                  label: 'Download PDF',
                  icon: Icons.picture_as_pdf_outlined,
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
          const SizedBox(height: 20),
          Text('Billing', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ActionChip(
                avatar: const Icon(Icons.receipt_long_outlined, size: 18),
                label: const Text('Invoices'),
                onPressed: () => context.push(Routes.invoices),
              ),
              ActionChip(
                avatar: const Icon(Icons.badge_outlined, size: 18),
                label: const Text('Billing profile'),
                onPressed: () => context.push(Routes.billing),
              ),
              ActionChip(
                avatar: const Icon(Icons.description_outlined, size: 18),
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

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(platformAnalyticsProvider),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Platform overview', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SectionCard(
            child: AsyncValueView(
              value: analyticsAsync,
              onRetry: () => ref.invalidate(platformAnalyticsProvider),
              data: (analytics) => RoyaltyAnalyticsChart(analytics: analytics),
            ),
          ),
          const SizedBox(height: 20),
          Text('Manage', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.6,
            children: [
              _ManageTile(
                icon: Icons.edit_note_rounded,
                label: 'Royalty entry',
                onTap: () => context.push(Routes.adminRoyalties),
              ),
              _ManageTile(
                icon: Icons.request_quote_outlined,
                label: 'Withdrawals queue',
                onTap: () => context.push(FinancialRoutePaths.adminWithdrawals),
              ),
              _ManageTile(
                icon: Icons.receipt_long_outlined,
                label: 'Invoices',
                onTap: () => context.push(Routes.invoices),
              ),
              _ManageTile(
                icon: Icons.payments_outlined,
                label: 'Payments',
                onTap: () => context.push(Routes.adminPayments),
              ),
              _ManageTile(
                icon: Icons.subscriptions_outlined,
                label: 'Subscriptions',
                onTap: () => context.push(Routes.adminSubscriptions),
              ),
              _ManageTile(
                icon: Icons.local_offer_outlined,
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
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(icon, color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(child: Text(label, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600))),
            ],
          ),
        ),
      ),
    );
  }
}
