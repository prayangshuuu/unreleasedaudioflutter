import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_providers.dart';
import '../../../models/paginated.dart';
import '../models/royalty_entry.dart';
import '../models/royalty_release.dart';
import '../models/withdrawal_request.dart';

/// Wraps every admin-facing `/admin/financial/*` and `/royalties/*` endpoint:
/// the royalty-entry release picker, per-release entry form, withdrawal
/// queue, and platform analytics.
class RoyaltyRepository {
  final ApiClient _client;

  RoyaltyRepository(this._client);

  Future<Paginated<RoyaltyReleaseOption>> releases({int page = 1, String? search}) async {
    final data = await _client.get('/admin/financial', query: {
      'page': page,
      if (search != null && search.isNotEmpty) 'search': search,
    }) as Map<String, dynamic>;
    final releasesJson = data['releases'] as Map<String, dynamic>;
    return Paginated.fromJson(releasesJson, RoyaltyReleaseOption.fromJson);
  }

  Future<RoyaltyEntryFormData> entryForm(String releasePublicId, {int? year}) async {
    final data = await _client.get(
      '/admin/financial/create/$releasePublicId',
      query: {if (year != null) 'year': year},
    );
    return RoyaltyEntryFormData.fromJson(data as Map<String, dynamic>);
  }

  /// [royalties] maps trackId -> {'dollar': {month: amount}, 'streams': {month: count}}.
  Future<void> storeEntries({
    required String releasePublicId,
    required int year,
    required Map<String, Map<String, Map<String, num>>> royalties,
  }) {
    return _client.post('/admin/financial/store/$releasePublicId', data: {
      'year': year,
      'royalties': royalties,
    });
  }

  Future<Paginated<WithdrawalRequest>> withdrawals({int page = 1}) async {
    final data = await _client.get('/admin/financial/withdrawals', query: {'page': page});
    return Paginated.fromJson(data as Map<String, dynamic>, WithdrawalRequest.fromJson);
  }

  Future<void> processWithdrawal(int withdrawalId, {required bool approve, String? adminNotes}) {
    return _client.post('/admin/financial/withdrawals/$withdrawalId/process', data: {
      'status': approve ? 'approved' : 'rejected',
      if (adminNotes != null && adminNotes.isNotEmpty) 'admin_notes': adminNotes,
    });
  }

  Future<RoyaltyAnalytics> analytics({int? year}) async {
    final data = await _client.get('/admin/financial/analytics', query: {if (year != null) 'year': year});
    return RoyaltyAnalytics.fromJson(data as Map<String, dynamic>);
  }

  Future<void> batchGenerateStatements(int year) {
    return _client.post('/admin/financial/batch-generate-statements', data: {'year': year});
  }
}

final royaltyRepositoryProvider = Provider<RoyaltyRepository>((ref) {
  return RoyaltyRepository(ref.watch(apiClientProvider));
});

final platformAnalyticsProvider = FutureProvider.autoDispose<RoyaltyAnalytics>((ref) {
  return ref.watch(royaltyRepositoryProvider).analytics();
});
