import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_providers.dart';
import 'plan_model.dart';

class PlanRepository {
  final ApiClient _client;

  PlanRepository(this._client);

  /// Note: `/plans` only ever returns *active* plans (see
  /// `PlanApiController::index`) — there is no admin endpoint that also
  /// lists inactive/draft plans, so that's the full list this screen can show.
  Future<List<PlanModel>> list() async {
    final data = await _client.get('/plans');
    return (data as List).map((e) => PlanModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<PlanModel> show(int id) async {
    final data = await _client.get('/plans/$id');
    return PlanModel.fromJson(data as Map<String, dynamic>);
  }

  Future<PlanModel> create({
    required String name,
    required String slug,
    double? monthlyPrice,
    double? yearlyPrice,
    required int maxLabels,
    required int maxArtists,
    required int maxReleases,
    required int maxUsers,
    String? assignRoleOnPurchase,
  }) async {
    final data = await _client.post('/plans', data: {
      'name': name,
      'slug': slug,
      'monthly_price': monthlyPrice,
      'yearly_price': yearlyPrice,
      'max_labels': maxLabels,
      'max_artists': maxArtists,
      'max_releases': maxReleases,
      'max_users': maxUsers,
      if (assignRoleOnPurchase != null) 'assign_role_on_purchase': assignRoleOnPurchase,
    });
    return PlanModel.fromJson(data as Map<String, dynamic>);
  }

  Future<PlanModel> update(
    int id, {
    required String name,
    required String slug,
    double? monthlyPrice,
    double? yearlyPrice,
    required int maxLabels,
    required int maxArtists,
    required int maxReleases,
    required int maxUsers,
    String? assignRoleOnPurchase,
  }) async {
    final data = await _client.put('/plans/$id', data: {
      'name': name,
      'slug': slug,
      'monthly_price': monthlyPrice,
      'yearly_price': yearlyPrice,
      'max_labels': maxLabels,
      'max_artists': maxArtists,
      'max_releases': maxReleases,
      'max_users': maxUsers,
      if (assignRoleOnPurchase != null) 'assign_role_on_purchase': assignRoleOnPurchase,
    });
    return PlanModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> delete(int id) => _client.delete('/plans/$id');
}

final planRepositoryProvider = Provider<PlanRepository>((ref) {
  return PlanRepository(ref.watch(apiClientProvider));
});
