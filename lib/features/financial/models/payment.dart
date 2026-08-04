import 'parsing.dart';

/// Mirrors `PaymentResource`.
class Payment {
  final int id;
  final RefSummary? user;
  final RefSummary? label;
  final String? subscriptionPlanName;
  final double amount;
  final String? currency;
  final String method;
  final String? transactionId;
  final String status;
  final String? notes;
  final String? recorder;
  final String? paidAt;
  final String? createdAt;

  Payment({
    required this.id,
    this.user,
    this.label,
    this.subscriptionPlanName,
    required this.amount,
    this.currency,
    required this.method,
    this.transactionId,
    required this.status,
    this.notes,
    this.recorder,
    this.paidAt,
    this.createdAt,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    final subscriptionJson = json['subscription'];
    return Payment(
      id: asInt(json['id']),
      user: RefSummary.fromJsonOrNull(json['user']),
      label: RefSummary.fromJsonOrNull(json['label']),
      subscriptionPlanName: (subscriptionJson is Map) ? subscriptionJson['plan']?.toString() : null,
      amount: asDouble(json['amount']),
      currency: json['currency']?.toString(),
      method: json['method']?.toString() ?? 'manual',
      transactionId: json['transaction_id']?.toString(),
      status: json['status']?.toString() ?? 'pending',
      notes: json['notes']?.toString(),
      recorder: json['recorder']?.toString(),
      paidAt: json['paid_at']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }
}
