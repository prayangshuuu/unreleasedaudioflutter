import 'parsing.dart';

/// Mirrors `SubscriptionResource`. `status` is one of `active`, `trial`,
/// `paused`, `canceled`.
class Subscription {
  final int id;
  final RefSummary? user;
  final int? planId;
  final String? planName;
  final double? planMonthlyPrice;
  final String status;
  final bool isActive;
  final String? startsAt;
  final String? endsAt;
  final String? trialEndsAt;
  final String? createdAt;

  Subscription({
    required this.id,
    this.user,
    this.planId,
    this.planName,
    this.planMonthlyPrice,
    required this.status,
    required this.isActive,
    this.startsAt,
    this.endsAt,
    this.trialEndsAt,
    this.createdAt,
  });

  factory Subscription.fromJson(Map<String, dynamic> json) {
    final planJson = json['plan'];
    return Subscription(
      id: asInt(json['id']),
      user: RefSummary.fromJsonOrNull(json['user']),
      planId: (planJson is Map) ? asIntOrNull(planJson['id']) : null,
      planName: (planJson is Map) ? planJson['name']?.toString() : null,
      planMonthlyPrice: (planJson is Map) ? asDoubleOrNull(planJson['monthly_price']) : null,
      status: json['status']?.toString() ?? 'active',
      isActive: json['is_active'] as bool? ?? false,
      startsAt: json['starts_at']?.toString(),
      endsAt: json['ends_at']?.toString(),
      trialEndsAt: json['trial_ends_at']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }
}
