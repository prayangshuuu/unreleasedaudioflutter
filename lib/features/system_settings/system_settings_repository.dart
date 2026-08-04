import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_providers.dart';
import 'system_settings_models.dart';

/// Wraps the admin-only `/settings` endpoints. Every `update*` call is a
/// `POST` per the backend routes (not PATCH) — see `routes/api.php`.
class SystemSettingsRepository {
  final ApiClient _client;

  SystemSettingsRepository(this._client);

  Future<SystemSettingsData> get() async {
    final data = await _client.get('/settings') as Map<String, dynamic>;
    final settings = (data['settings'] as Map).cast<String, dynamic>();
    return SystemSettingsData.fromJson(settings);
  }

  Future<void> updateGeneral({
    required String appName,
    required String supportEmail,
    required String defaultCurrency,
    required String footerTagline,
    required String footerCopyrightText,
    required bool footerShowSocial,
    required String footerFacebookUrl,
    required String footerTwitterUrl,
    required String footerInstagramUrl,
    required String footerYoutubeUrl,
  }) =>
      _client.post('/settings/general', data: {
        'app_name': appName,
        'support_email': supportEmail,
        'default_currency': defaultCurrency,
        'footer_tagline': footerTagline,
        'footer_copyright_text': footerCopyrightText,
        'footer_show_social': footerShowSocial,
        'footer_facebook_url': footerFacebookUrl,
        'footer_twitter_url': footerTwitterUrl,
        'footer_instagram_url': footerInstagramUrl,
        'footer_youtube_url': footerYoutubeUrl,
      });

  Future<void> updateEmail({
    required String smtpHost,
    required String smtpPort,
    required String smtpUsername,
    String? smtpPassword,
    required String smtpEncryption,
    required String mailFromName,
    required String mailFromEmail,
  }) =>
      _client.post('/settings/email', data: {
        'smtp_host': smtpHost,
        if (smtpPort.isNotEmpty) 'smtp_port': int.tryParse(smtpPort),
        'smtp_username': smtpUsername,
        if (smtpPassword != null && smtpPassword.isNotEmpty) 'smtp_password': smtpPassword,
        'smtp_encryption': smtpEncryption,
        'mail_from_name': mailFromName,
        'mail_from_email': mailFromEmail,
      });

  Future<void> updateBilling({
    required bool subscriptionsEnabled,
    required bool revenueLockUnpaidInvoice,
    required bool taxVatEnabled,
    required String defaultTaxRate,
    required bool invoiceReminderEnabled,
  }) =>
      _client.post('/settings/billing', data: {
        'subscriptions_enabled': subscriptionsEnabled,
        'revenue_lock_unpaid_invoice': revenueLockUnpaidInvoice,
        'tax_vat_enabled': taxVatEnabled,
        'default_tax_rate': double.tryParse(defaultTaxRate) ?? 0,
        'invoice_reminder_enabled': invoiceReminderEnabled,
      });

  Future<void> updateSecurity({
    required bool forceEmailVerification,
    required bool forceStrongPasswords,
  }) =>
      _client.post('/settings/security', data: {
        'force_email_verification': forceEmailVerification,
        'force_strong_passwords': forceStrongPasswords,
      });

  Future<void> updateDistribution({
    required bool audioDistributionEnabled,
    required bool videoDistributionEnabled,
  }) =>
      _client.post('/settings/distribution', data: {
        'audio_distribution_enabled': audioDistributionEnabled,
        'video_distribution_enabled': videoDistributionEnabled,
      });

  Future<void> updateFooter({
    required String footerTagline,
    required String footerCopyrightText,
    required bool footerShowSocial,
    required String footerFacebookUrl,
    required String footerTwitterUrl,
    required String footerInstagramUrl,
    required String footerYoutubeUrl,
  }) =>
      _client.post('/settings/footer', data: {
        'footer_tagline': footerTagline,
        'footer_copyright_text': footerCopyrightText,
        'footer_show_social': footerShowSocial,
        'footer_facebook_url': footerFacebookUrl,
        'footer_twitter_url': footerTwitterUrl,
        'footer_instagram_url': footerInstagramUrl,
        'footer_youtube_url': footerYoutubeUrl,
      });

  Future<void> sendTestEmail() => _client.post('/settings/test-email');

  Future<void> updateRoles({
    required String roleArtistMaxLabels,
    required String roleArtistMaxArtists,
    required String roleLabelMaxLabels,
    required String roleLabelMaxArtists,
  }) =>
      _client.post('/settings/roles', data: {
        'role_artist_max_labels': int.tryParse(roleArtistMaxLabels) ?? 0,
        'role_artist_max_artists': int.tryParse(roleArtistMaxArtists) ?? 0,
        'role_label_max_labels': int.tryParse(roleLabelMaxLabels) ?? 0,
        'role_label_max_artists': int.tryParse(roleLabelMaxArtists) ?? 0,
      });

  Future<Map<String, dynamic>> export() async {
    final data = await _client.get('/settings/export');
    return data as Map<String, dynamic>;
  }

  Future<void> import(String filePath) => _client.multipart('/settings/import', files: {'settings_file': filePath});
}

final systemSettingsRepositoryProvider = Provider<SystemSettingsRepository>((ref) {
  return SystemSettingsRepository(ref.watch(apiClientProvider));
});

final systemSettingsProvider = FutureProvider.autoDispose<SystemSettingsData>((ref) {
  return ref.watch(systemSettingsRepositoryProvider).get();
});
