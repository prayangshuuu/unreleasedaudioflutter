/// Central registry of every top-level route path in the app. Feature
/// modules reference these constants instead of hardcoding path strings, so
/// a path never drifts between the router, the drawer, and in-app links.
class Routes {
  Routes._();

  // Auth
  static const splash = '/splash';
  static const login = '/login';
  static const twoFactor = '/two-factor';

  // Shell tabs (StatefulShellRoute branches)
  static const dashboard = '/dashboard';
  static const releases = '/releases';
  static const financial = '/financial';
  static const notifications = '/notifications';

  // Core catalog (batch 2)
  static const releaseDetail = '/releases/:id';
  static const releaseCreate = '/releases/new';
  static const releaseTransfer = '/releases/transfer';
  static const tracks = '/tracks';
  static const trackDetail = '/tracks/:id';
  static const artists = '/artists';
  static const artistDetail = '/artists/:id';
  static const artistCreate = '/artists/new';
  static const labels = '/labels';
  static const labelDetail = '/labels/:id';
  static const labelCreate = '/labels/new';
  static const videoReleases = '/video-releases';
  static const videoReleaseDetail = '/video-releases/:id';

  // Financial (batch 3)
  static const billing = '/billing';
  static const invoices = '/billing/invoices';
  static const invoiceDetail = '/billing/invoices/:id';
  static const taxInfo = '/billing/tax';
  static const adminPayments = '/admin/payments';
  static const adminSubscriptions = '/admin/subscriptions';
  static const adminCoupons = '/admin/coupons';
  static const adminRoyalties = '/admin/financial';

  // Support / content (batch 4)
  static const tickets = '/tickets';
  static const ticketDetail = '/tickets/:id';
  static const faqs = '/faqs';
  static const downloads = '/downloads';
  static const smartLinks = '/smartlinks';
  static const smartLinkDetail = '/smartlinks/:id';

  // Platform / admin (batch 5)
  static const adminUsers = '/admin/users';
  static const adminUserDetail = '/admin/users/:id';
  static const adminAuditLogs = '/admin/audit-logs';
  static const webhooks = '/webhooks';
  static const adminSettings = '/admin/settings';
  static const apiTokens = '/settings/api-tokens';

  // Catalog / lookup metadata (batch 1) — all under one admin-facing section
  static const catalogMetadata = '/admin/catalog';
  static const catalogGenres = '/admin/catalog/genres';
  static const catalogLanguages = '/admin/catalog/languages';
  static const catalogTerritories = '/admin/catalog/territories';
  static const catalogStores = '/admin/catalog/stores';
  static const catalogCreditCategories = '/admin/catalog/credit-categories';
  static const catalogCurrencies = '/admin/catalog/currencies';
  static const catalogPlans = '/admin/catalog/plans';
  static const catalogServices = '/admin/catalog/services';
  static const adminFaqs = '/admin/faqs';

  // Profile
  static const profile = '/profile';
  static const brandGallery = '/brand-gallery';
}
