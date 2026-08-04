import 'package:go_router/go_router.dart';

import '../../core/router/route_names.dart';
import 'admin_coupons_screen.dart';
import 'admin_payments_screen.dart';
import 'admin_royalty_entry_screen.dart';
import 'admin_royalty_releases_screen.dart';
import 'admin_subscriptions_screen.dart';
import 'admin_withdrawals_screen.dart';
import 'billing_profile_screen.dart';
import 'financial_route_paths.dart';
import 'financial_screen.dart';
import 'invoice_detail_screen.dart';
import 'invoice_list_screen.dart';
import 'tax_info_screen.dart';
import 'withdrawal_screen.dart';

/// Every route owned by the financial/billing feature. `Routes.financial` is
/// the bottom-nav tab root — splice it into the shell branch in
/// `app_router.dart`; every other entry here is a normal pushed route and can
/// be dropped straight into the router's top-level `routes` list in place of
/// the matching placeholder.
final List<RouteBase> financialRoutes = [
  GoRoute(path: Routes.financial, builder: (context, state) => const FinancialScreen()),
  GoRoute(path: FinancialRoutePaths.withdraw, builder: (context, state) => const WithdrawalScreen()),

  GoRoute(path: Routes.billing, builder: (context, state) => const BillingProfileScreen()),
  GoRoute(path: Routes.taxInfo, builder: (context, state) => const TaxInfoScreen()),

  GoRoute(path: Routes.invoices, builder: (context, state) => const InvoiceListScreen()),
  GoRoute(
    path: Routes.invoiceDetail,
    builder: (context, state) {
      final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
      return InvoiceDetailScreen(invoiceId: id);
    },
  ),

  GoRoute(path: Routes.adminPayments, builder: (context, state) => const AdminPaymentsScreen()),
  GoRoute(path: Routes.adminSubscriptions, builder: (context, state) => const AdminSubscriptionsScreen()),
  GoRoute(path: Routes.adminCoupons, builder: (context, state) => const AdminCouponsScreen()),

  // Admin royalty entry: release picker, then per-release track/month form.
  GoRoute(path: Routes.adminRoyalties, builder: (context, state) => const AdminRoyaltyReleasesScreen()),
  GoRoute(
    path: '/admin/financial/:releasePublicId/entry',
    builder: (context, state) {
      final releaseId = state.pathParameters['releasePublicId'] ?? '';
      return AdminRoyaltyEntryScreen(releasePublicId: releaseId);
    },
  ),
  GoRoute(path: FinancialRoutePaths.adminWithdrawals, builder: (context, state) => const AdminWithdrawalsScreen()),
];
