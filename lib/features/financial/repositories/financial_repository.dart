import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_providers.dart';
import '../../../models/paginated.dart';
import '../models/payout_method.dart';
import '../models/royalty_entry.dart';
import '../models/withdrawal_request.dart';

/// The authenticated creator's balance snapshot — `GET /financial/balance`.
class FinancialBalance {
  final List<WithdrawalRequest> withdrawals;
  final List<PayoutMethod> payoutMethods;
  final double totalAccumulated;
  final double pendingWithdrawals;
  final double withdrawableBalance;

  FinancialBalance({
    required this.withdrawals,
    required this.payoutMethods,
    required this.totalAccumulated,
    required this.pendingWithdrawals,
    required this.withdrawableBalance,
  });

  factory FinancialBalance.fromJson(Map<String, dynamic> json) {
    return FinancialBalance(
      withdrawals: (json['withdrawals'] as List? ?? const [])
          .map((e) => WithdrawalRequest.fromJson((e as Map).cast<String, dynamic>()))
          .toList(),
      payoutMethods: (json['payout_methods'] as List? ?? const [])
          .map((e) => PayoutMethod.fromJson((e as Map).cast<String, dynamic>()))
          .toList(),
      totalAccumulated: _asDouble(json['total_accumulated']),
      pendingWithdrawals: _asDouble(json['pending_withdrawals']),
      withdrawableBalance: _asDouble(json['withdrawable_balance']),
    );
  }

  static double _asDouble(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0;
  }
}

/// Wraps every `/financial/*` (creator-facing royalties & withdrawals)
/// endpoint.
class FinancialRepository {
  final ApiClient _client;

  FinancialRepository(this._client);

  Future<Paginated<RoyaltyEntry>> statement({int page = 1, int? year, String? month}) async {
    final data = await _client.get('/financial/statement', query: {
      'page': page,
      if (year != null) 'year': year,
      if (month != null) 'month': month,
    });
    return Paginated.fromJson(data as Map<String, dynamic>, RoyaltyEntry.fromJson);
  }

  Future<FinancialBalance> balance() async {
    final data = await _client.get('/financial/balance');
    return FinancialBalance.fromJson(data as Map<String, dynamic>);
  }

  Future<void> withdraw({required double amount, required int payoutMethodId}) {
    return _client.post('/financial/withdraw', data: {
      'amount': amount,
      'payout_method_id': payoutMethodId,
    });
  }

  Future<PayoutMethod> addPayoutMethod({
    required String methodType,
    required String accountHolderName,
    String? accountNumber,
    String? bankName,
    String? swiftCode,
    String? branchRoutingNumber,
    String? bankCity,
    String? country,
    String? mobileNumber,
  }) async {
    final data = await _client.post('/financial/payout-methods', data: {
      'method_type': methodType,
      'account_holder_name': accountHolderName,
      if (accountNumber != null) 'account_number': accountNumber,
      if (bankName != null) 'bank_name': bankName,
      if (swiftCode != null) 'swift_code': swiftCode,
      if (branchRoutingNumber != null) 'branch_routing_number': branchRoutingNumber,
      if (bankCity != null) 'bank_city': bankCity,
      if (country != null) 'country': country,
      if (mobileNumber != null) 'mobile_number': mobileNumber,
    });
    return PayoutMethod.fromJson(data as Map<String, dynamic>);
  }

  Future<RoyaltyAnalytics> analytics({int? year}) async {
    final data = await _client.get('/financial/analytics', query: {if (year != null) 'year': year});
    return RoyaltyAnalytics.fromJson(data as Map<String, dynamic>);
  }
}

final financialRepositoryProvider = Provider<FinancialRepository>((ref) {
  return FinancialRepository(ref.watch(apiClientProvider));
});

final financialBalanceProvider = FutureProvider.autoDispose<FinancialBalance>((ref) {
  return ref.watch(financialRepositoryProvider).balance();
});

final financialAnalyticsProvider = FutureProvider.autoDispose<RoyaltyAnalytics>((ref) {
  return ref.watch(financialRepositoryProvider).analytics();
});
