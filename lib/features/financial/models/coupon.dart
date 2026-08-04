import '../../../core/utils/formatters.dart';
import 'parsing.dart';

/// Mirrors `CouponResource`. `type` is `percentage` or `fixed`.
class Coupon {
  final int id;
  final String code;
  final String type;
  final double value;
  final String? currency;
  final int? maxUses;
  final int timesUsed;
  final bool isValid;
  final String? expiresAt;
  final bool isActive;
  final String? createdAt;

  Coupon({
    required this.id,
    required this.code,
    required this.type,
    required this.value,
    this.currency,
    this.maxUses,
    required this.timesUsed,
    required this.isValid,
    this.expiresAt,
    required this.isActive,
    this.createdAt,
  });

  String get valueLabel => type == 'percentage' ? '${AppFormatters.number(value)}%' : AppFormatters.currency(value, symbol: currency ?? r'$');

  factory Coupon.fromJson(Map<String, dynamic> json) {
    return Coupon(
      id: asInt(json['id']),
      code: json['code']?.toString() ?? '',
      type: json['type']?.toString() ?? 'fixed',
      value: asDouble(json['value']),
      currency: json['currency']?.toString(),
      maxUses: asIntOrNull(json['max_uses']),
      timesUsed: asInt(json['times_used']),
      isValid: json['is_valid'] as bool? ?? false,
      expiresAt: json['expires_at']?.toString(),
      isActive: json['is_active'] as bool? ?? true,
      createdAt: json['created_at']?.toString(),
    );
  }
}
