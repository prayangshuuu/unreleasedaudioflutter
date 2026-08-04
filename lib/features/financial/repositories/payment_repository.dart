import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_providers.dart';
import '../../../models/paginated.dart';
import '../models/parsing.dart';
import '../models/payment.dart';

/// `/admin/payments/dashboard` — gateway health + unpaid-invoice stats.
class PaymentDashboard {
  final Map<String, dynamic> gatewayStatus;
  final int unpaidCount;
  final double unpaidTotal;
  final List<dynamic> recentFailed;
  final List<String> activeGateways;

  PaymentDashboard({
    required this.gatewayStatus,
    required this.unpaidCount,
    required this.unpaidTotal,
    required this.recentFailed,
    required this.activeGateways,
  });

  factory PaymentDashboard.fromJson(Map<String, dynamic> json) {
    final stats = json['stats'] as Map<String, dynamic>? ?? const {};
    return PaymentDashboard(
      gatewayStatus: (json['gateway_status'] as Map?)?.cast<String, dynamic>() ?? const {},
      unpaidCount: asInt(stats['unpaid_count']),
      unpaidTotal: asDouble(stats['unpaid_total']),
      recentFailed: (stats['recent_failed'] as List?) ?? const [],
      activeGateways: (json['active_gateways'] as List? ?? const []).map((e) => e.toString()).toList(),
    );
  }
}

/// Wraps every `/admin/payments/*` endpoint.
class PaymentRepository {
  final ApiClient _client;

  PaymentRepository(this._client);

  Future<Paginated<Payment>> list({int page = 1}) async {
    final data = await _client.get('/admin/payments', query: {'page': page});
    return Paginated.fromJson(data as Map<String, dynamic>, Payment.fromJson);
  }

  Future<Payment> show(int id) async {
    final data = await _client.get('/admin/payments/$id');
    return Payment.fromJson(data as Map<String, dynamic>);
  }

  Future<Payment> record({
    required int userId,
    required double amount,
    String? transactionId,
    String? notes,
    required String status,
    required String paidAt,
  }) async {
    final data = await _client.post('/admin/payments', data: {
      'user_id': userId,
      'amount': amount,
      if (transactionId != null) 'transaction_id': transactionId,
      if (notes != null) 'notes': notes,
      'status': status,
      'paid_at': paidAt,
    });
    return Payment.fromJson(data as Map<String, dynamic>);
  }

  Future<PaymentDashboard> dashboard() async {
    final data = await _client.get('/admin/payments/dashboard');
    return PaymentDashboard.fromJson(data as Map<String, dynamic>);
  }

  Future<void> retryFailedPayments() => _client.post('/admin/payments/retry');

  Future<void> toggleGateway(String gateway, bool enabled) {
    return _client.post('/admin/payments/toggle-gateway', data: {'gateway': gateway, 'enabled': enabled});
  }
}

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  return PaymentRepository(ref.watch(apiClientProvider));
});

final paymentDashboardProvider = FutureProvider.autoDispose<PaymentDashboard>((ref) {
  return ref.watch(paymentRepositoryProvider).dashboard();
});
