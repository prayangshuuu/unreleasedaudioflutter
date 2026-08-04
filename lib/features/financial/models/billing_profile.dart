import 'parsing.dart';

/// Mirrors `BillingProfileResource`.
class BillingProfile {
  final int id;
  final String? billingAddress;
  final String? billingCountry;
  final String? vatNumber;
  final double? taxRate;
  final String? createdAt;
  final String? updatedAt;

  BillingProfile({
    required this.id,
    this.billingAddress,
    this.billingCountry,
    this.vatNumber,
    this.taxRate,
    this.createdAt,
    this.updatedAt,
  });

  factory BillingProfile.fromJson(Map<String, dynamic> json) {
    return BillingProfile(
      id: asInt(json['id']),
      billingAddress: json['billing_address']?.toString(),
      billingCountry: json['billing_country']?.toString(),
      vatNumber: json['vat_number']?.toString(),
      taxRate: asDoubleOrNull(json['tax_rate']),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }
}

/// Response wrapper for `GET /profile/billing/details`: the profile plus the
/// platform's tax display settings.
class BillingProfileOverview {
  final BillingProfile profile;
  final bool taxEnabled;
  final double? defaultTaxRate;
  final String taxLabel;
  final double? appliedTaxRate;

  BillingProfileOverview({
    required this.profile,
    required this.taxEnabled,
    this.defaultTaxRate,
    required this.taxLabel,
    this.appliedTaxRate,
  });

  factory BillingProfileOverview.fromJson(Map<String, dynamic> json) {
    return BillingProfileOverview(
      profile: BillingProfile.fromJson((json['billing_profile'] as Map).cast<String, dynamic>()),
      taxEnabled: json['tax_enabled'] as bool? ?? false,
      defaultTaxRate: asDoubleOrNull(json['default_tax_rate']),
      taxLabel: json['tax_label']?.toString() ?? 'VAT',
      appliedTaxRate: asDoubleOrNull(json['applied_tax_rate']),
    );
  }
}
