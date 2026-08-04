/// Extra path constants for financial sub-screens that aren't part of the
/// core `Routes` registry (route_names.dart is owned outside this feature
/// and only lists the top-level paths each batch must implement) — kept
/// separate so both `financial_routes.dart` and any screen that navigates to
/// them can share the same literal strings without a circular import.
class FinancialRoutePaths {
  FinancialRoutePaths._();

  static const adminWithdrawals = '/admin/financial/withdrawals';
  static const withdraw = '/financial/withdraw';

  static String adminRoyaltyEntry(String releasePublicId) => '/admin/financial/$releasePublicId/entry';
}
