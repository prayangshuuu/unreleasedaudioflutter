import 'parsing.dart';
import 'payout_method.dart';

/// Mirrors `WithdrawalRequestResource`. `user` is only present when the admin
/// list endpoint eager-loads it.
class WithdrawalRequest {
  final int id;
  final RefSummary? user;
  final PayoutMethod? payoutMethod;
  final double amount;
  final String status;
  final String? adminNotes;
  final String? reviewer;
  final String? reviewedAt;
  final String? createdAt;

  WithdrawalRequest({
    required this.id,
    this.user,
    this.payoutMethod,
    required this.amount,
    required this.status,
    this.adminNotes,
    this.reviewer,
    this.reviewedAt,
    this.createdAt,
  });

  factory WithdrawalRequest.fromJson(Map<String, dynamic> json) {
    final payoutJson = json['payout_method'];
    return WithdrawalRequest(
      id: asInt(json['id']),
      user: RefSummary.fromJsonOrNull(json['user']),
      payoutMethod: (payoutJson is Map && payoutJson.isNotEmpty)
          ? PayoutMethod.fromJson(payoutJson.cast<String, dynamic>())
          : null,
      amount: asDouble(json['amount']),
      status: json['status']?.toString() ?? 'pending',
      adminNotes: json['admin_notes']?.toString(),
      reviewer: json['reviewer']?.toString(),
      reviewedAt: json['reviewed_at']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }
}
