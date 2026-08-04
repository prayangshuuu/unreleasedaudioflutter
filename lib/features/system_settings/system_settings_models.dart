/// Grouped system settings, mirroring the flat `settings` map returned by
/// `GET /settings` (`SystemSettingApiController::index`). Stored values are
/// always strings server-side (`SystemSetting::get`/`set`), including
/// booleans (`'0'`/`'1'`) and numbers — parsed here for convenience.
class SystemSettingsData {
  // General
  final String appName;
  final String? appLogo;
  final String supportEmail;
  final String defaultCurrency;

  // Email / SMTP
  final String smtpHost;
  final String smtpPort;
  final String smtpUsername;
  final String smtpEncryption;
  final String mailFromName;
  final String mailFromEmail;

  // Billing
  final bool subscriptionsEnabled;
  final bool revenueLockUnpaidInvoice;
  final bool taxVatEnabled;
  final String defaultTaxRate;
  final bool invoiceReminderEnabled;

  // Security
  final bool forceEmailVerification;
  final bool forceStrongPasswords;

  // Distribution
  final bool audioDistributionEnabled;
  final bool videoDistributionEnabled;

  // Footer
  final String footerTagline;
  final String footerCopyrightText;
  final String footerLinks;
  final bool footerShowSocial;
  final String footerFacebookUrl;
  final String footerTwitterUrl;
  final String footerInstagramUrl;
  final String footerYoutubeUrl;

  // Role / plan limits (RBAC)
  final String roleArtistMaxLabels;
  final String roleArtistMaxArtists;
  final String roleLabelMaxLabels;
  final String roleLabelMaxArtists;

  SystemSettingsData({
    required this.appName,
    this.appLogo,
    required this.supportEmail,
    required this.defaultCurrency,
    required this.smtpHost,
    required this.smtpPort,
    required this.smtpUsername,
    required this.smtpEncryption,
    required this.mailFromName,
    required this.mailFromEmail,
    required this.subscriptionsEnabled,
    required this.revenueLockUnpaidInvoice,
    required this.taxVatEnabled,
    required this.defaultTaxRate,
    required this.invoiceReminderEnabled,
    required this.forceEmailVerification,
    required this.forceStrongPasswords,
    required this.audioDistributionEnabled,
    required this.videoDistributionEnabled,
    required this.footerTagline,
    required this.footerCopyrightText,
    required this.footerLinks,
    required this.footerShowSocial,
    required this.footerFacebookUrl,
    required this.footerTwitterUrl,
    required this.footerInstagramUrl,
    required this.footerYoutubeUrl,
    required this.roleArtistMaxLabels,
    required this.roleArtistMaxArtists,
    required this.roleLabelMaxLabels,
    required this.roleLabelMaxArtists,
  });

  static String _str(Map<String, dynamic> s, String key) => s[key]?.toString() ?? '';

  static bool _bool(Map<String, dynamic> s, String key) {
    final v = s[key];
    return v == true || v == '1' || v == 1 || v == 'true';
  }

  factory SystemSettingsData.fromJson(Map<String, dynamic> s) => SystemSettingsData(
        appName: _str(s, 'app_name'),
        appLogo: s['app_logo']?.toString(),
        supportEmail: _str(s, 'support_email'),
        defaultCurrency: _str(s, 'default_currency'),
        smtpHost: _str(s, 'smtp_host'),
        smtpPort: _str(s, 'smtp_port'),
        smtpUsername: _str(s, 'smtp_username'),
        smtpEncryption: _str(s, 'smtp_encryption').isEmpty ? 'tls' : _str(s, 'smtp_encryption'),
        mailFromName: _str(s, 'mail_from_name'),
        mailFromEmail: _str(s, 'mail_from_email'),
        subscriptionsEnabled: _bool(s, 'subscriptions_enabled'),
        revenueLockUnpaidInvoice: _bool(s, 'revenue_lock_unpaid_invoice'),
        taxVatEnabled: _bool(s, 'tax_vat_enabled'),
        defaultTaxRate: _str(s, 'default_tax_rate'),
        invoiceReminderEnabled: _bool(s, 'invoice_reminder_enabled'),
        forceEmailVerification: _bool(s, 'force_email_verification'),
        forceStrongPasswords: _bool(s, 'force_strong_passwords'),
        audioDistributionEnabled: _bool(s, 'audio_distribution_enabled'),
        videoDistributionEnabled: _bool(s, 'video_distribution_enabled'),
        footerTagline: _str(s, 'footer_tagline'),
        footerCopyrightText: _str(s, 'footer_copyright_text'),
        footerLinks: _str(s, 'footer_links'),
        footerShowSocial: _bool(s, 'footer_show_social'),
        footerFacebookUrl: _str(s, 'footer_facebook_url'),
        footerTwitterUrl: _str(s, 'footer_twitter_url'),
        footerInstagramUrl: _str(s, 'footer_instagram_url'),
        footerYoutubeUrl: _str(s, 'footer_youtube_url'),
        roleArtistMaxLabels: _str(s, 'role_artist_max_labels'),
        roleArtistMaxArtists: _str(s, 'role_artist_max_artists'),
        roleLabelMaxLabels: _str(s, 'role_label_max_labels'),
        roleLabelMaxArtists: _str(s, 'role_label_max_artists'),
      );
}
