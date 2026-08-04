import 'parsing.dart';

/// Lightweight plan shape used by the subscription-assignment flow (the
/// `/admin/subscriptions/{userId}/create` endpoint returns raw `Plan` model
/// attributes, not a `PlanResource`, but the fields line up with
/// `PlanResource`).
class PlanSummary {
  final int id;
  final String name;
  final String? slug;
  final double monthlyPrice;
  final double? yearlyPrice;
  final bool isActive;

  PlanSummary({
    required this.id,
    required this.name,
    this.slug,
    required this.monthlyPrice,
    this.yearlyPrice,
    required this.isActive,
  });

  factory PlanSummary.fromJson(Map<String, dynamic> json) {
    return PlanSummary(
      id: asInt(json['id']),
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString(),
      monthlyPrice: asDouble(json['monthly_price']),
      yearlyPrice: asDoubleOrNull(json['yearly_price']),
      isActive: json['is_active'] as bool? ?? true,
    );
  }
}

/// A user in the subscription-assignment candidate list
/// (`GET /admin/subscriptions/assign`) — raw `User` model JSON with
/// `subscription.plan` and `roles` eager-loaded.
class AssignableUser {
  final int id;
  final String name;
  final String email;
  final String? currentPlanName;

  AssignableUser({required this.id, required this.name, required this.email, this.currentPlanName});

  factory AssignableUser.fromJson(Map<String, dynamic> json) {
    final subscriptionJson = json['subscription'];
    final planJson = (subscriptionJson is Map) ? subscriptionJson['plan'] : null;
    return AssignableUser(
      id: asInt(json['id']),
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      currentPlanName: (planJson is Map) ? planJson['name']?.toString() : null,
    );
  }
}
