import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_providers.dart';
import '../../core/auth/auth_provider.dart';
import '../../models/user.dart';

class DashboardSummary {
  // Customer fields
  final double? withdrawableBalance;
  final double? totalAccumulated;
  final double? pendingWithdrawals;
  final List<Map<String, dynamic>> recentReleases;

  // Admin fields
  final int? pendingApprovalsCount;
  final double? yearToDateEarnings;
  final int? yearToDateStreams;

  final int unreadNotifications;

  DashboardSummary({
    this.withdrawableBalance,
    this.totalAccumulated,
    this.pendingWithdrawals,
    this.recentReleases = const [],
    this.pendingApprovalsCount,
    this.yearToDateEarnings,
    this.yearToDateStreams,
    this.unreadNotifications = 0,
  });
}

class DashboardRepository {
  final ApiClient _client;

  DashboardRepository(this._client);

  Future<DashboardSummary> load(AppUser user) async {
    if (user.isAdmin) {
      return _loadAdmin();
    }
    return _loadCustomer();
  }

  Future<DashboardSummary> _loadCustomer() async {
    final results = await Future.wait([
      _client.get('/financial/balance'),
      _client.get('/releases', query: {'page': 1}),
      _client.get('/notifications/latest'),
    ]);

    final balance = results[0] as Map<String, dynamic>;
    final releases = results[1] as Map<String, dynamic>;
    final notifications = results[2] as Map<String, dynamic>;

    final releaseItems = (releases['data'] as List? ?? const [])
        .cast<Map<String, dynamic>>()
        .take(5)
        .toList();

    return DashboardSummary(
      withdrawableBalance: _asDouble(balance['withdrawable_balance']),
      totalAccumulated: _asDouble(balance['total_accumulated']),
      pendingWithdrawals: _asDouble(balance['pending_withdrawals']),
      recentReleases: releaseItems,
      unreadNotifications: notifications['unread_count'] as int? ?? 0,
    );
  }

  Future<DashboardSummary> _loadAdmin() async {
    final results = await Future.wait([
      _client.get('/releases', query: {'status': 'submitted', 'page': 1}),
      _client.get('/admin/financial/analytics'),
      _client.get('/notifications/latest'),
    ]);

    final pending = results[0] as Map<String, dynamic>;
    final analytics = results[1] as Map<String, dynamic>;
    final notifications = results[2] as Map<String, dynamic>;

    final meta = pending['meta'] as Map<String, dynamic>?;
    final earnings = (analytics['earnings_data'] as List? ?? const []).cast<num>();
    final streams = (analytics['stream_data'] as List? ?? const []).cast<num>();

    final releaseItems = (pending['data'] as List? ?? const [])
        .cast<Map<String, dynamic>>()
        .take(5)
        .toList();

    return DashboardSummary(
      recentReleases: releaseItems,
      pendingApprovalsCount: meta?['total'] as int? ?? releaseItems.length,
      yearToDateEarnings: earnings.fold<double>(0, (sum, v) => sum + v.toDouble()),
      yearToDateStreams: streams.fold<int>(0, (sum, v) => sum + v.toInt()),
      unreadNotifications: notifications['unread_count'] as int? ?? 0,
    );
  }

  double? _asDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository(ref.watch(apiClientProvider));
});

final dashboardSummaryProvider = FutureProvider.autoDispose<DashboardSummary>((ref) async {
  final user = ref.watch(authProviderUserOrThrow);
  return ref.watch(dashboardRepositoryProvider).load(user);
});
