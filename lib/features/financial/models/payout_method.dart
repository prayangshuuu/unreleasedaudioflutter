import 'parsing.dart';

/// Mirrors `PayoutMethodResource`. `methodType` is one of `banking`, `bkash`,
/// `nagad` per `StorePayoutMethodRequest`.
class PayoutMethod {
  final int id;
  final String methodType;
  final bool isPrimary;
  final String? label;
  final String? accountHolderName;
  final String? accountNumber;
  final String? bankName;
  final String? swiftCode;
  final String? branchRoutingNumber;
  final String? bankStreetAddress;
  final String? bankCity;
  final String? province;
  final String? zipCode;
  final String? country;
  final String? mobileNumber;
  final String? createdAt;

  PayoutMethod({
    required this.id,
    required this.methodType,
    required this.isPrimary,
    this.label,
    this.accountHolderName,
    this.accountNumber,
    this.bankName,
    this.swiftCode,
    this.branchRoutingNumber,
    this.bankStreetAddress,
    this.bankCity,
    this.province,
    this.zipCode,
    this.country,
    this.mobileNumber,
    this.createdAt,
  });

  String get displayName {
    if (label != null && label!.isNotEmpty) return label!;
    switch (methodType) {
      case 'banking':
        return bankName != null ? 'Bank · $bankName' : 'Bank transfer';
      case 'bkash':
        return 'bKash · ${mobileNumber ?? ''}';
      case 'nagad':
        return 'Nagad · ${mobileNumber ?? ''}';
      default:
        return methodType;
    }
  }

  factory PayoutMethod.fromJson(Map<String, dynamic> json) {
    return PayoutMethod(
      id: asInt(json['id']),
      methodType: json['method_type']?.toString() ?? '',
      isPrimary: json['is_primary'] as bool? ?? false,
      label: json['label']?.toString(),
      accountHolderName: json['account_holder_name']?.toString(),
      accountNumber: json['account_number']?.toString(),
      bankName: json['bank_name']?.toString(),
      swiftCode: json['swift_code']?.toString(),
      branchRoutingNumber: json['branch_routing_number']?.toString(),
      bankStreetAddress: json['bank_street_address']?.toString(),
      bankCity: json['bank_city']?.toString(),
      province: json['province']?.toString(),
      zipCode: json['zip_code']?.toString(),
      country: json['country']?.toString(),
      mobileNumber: json['mobile_number']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }
}
