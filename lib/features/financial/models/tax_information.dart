import 'parsing.dart';

/// Mirrors `TaxInformationResource`. `formType` is one of `W-9`, `W-8BEN`,
/// `W-8BEN-E`.
class TaxInformation {
  final int id;
  final String formType;
  final String legalName;
  final String? entityType;
  final String addressLine1;
  final String? addressLine2;
  final String city;
  final String? state;
  final String? postalCode;
  final String country;
  final bool treatyBenefitsClaimed;
  final bool hasDocument;
  final String status;
  final String? adminNotes;
  final String? verifiedAt;
  final String? createdAt;

  TaxInformation({
    required this.id,
    required this.formType,
    required this.legalName,
    this.entityType,
    required this.addressLine1,
    this.addressLine2,
    required this.city,
    this.state,
    this.postalCode,
    required this.country,
    required this.treatyBenefitsClaimed,
    required this.hasDocument,
    required this.status,
    this.adminNotes,
    this.verifiedAt,
    this.createdAt,
  });

  bool get isVerified => status == 'verified';

  factory TaxInformation.fromJson(Map<String, dynamic> json) {
    return TaxInformation(
      id: asInt(json['id']),
      formType: json['form_type']?.toString() ?? 'W-9',
      legalName: json['legal_name']?.toString() ?? '',
      entityType: json['entity_type']?.toString(),
      addressLine1: json['address_line_1']?.toString() ?? '',
      addressLine2: json['address_line_2']?.toString(),
      city: json['city']?.toString() ?? '',
      state: json['state']?.toString(),
      postalCode: json['postal_code']?.toString(),
      country: json['country']?.toString() ?? '',
      treatyBenefitsClaimed: json['treaty_benefits_claimed'] as bool? ?? false,
      hasDocument: json['has_document'] as bool? ?? false,
      status: json['status']?.toString() ?? 'pending',
      adminNotes: json['admin_notes']?.toString(),
      verifiedAt: json['verified_at']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }
}
