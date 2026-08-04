import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_providers.dart';
import 'territory_model.dart';

class TerritoryRepository {
  final ApiClient _client;

  TerritoryRepository(this._client);

  Future<List<ContinentModel>> list() async {
    final data = await _client.get('/territories');
    return (data as List).map((e) => ContinentModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<ContinentModel> show(int id) async {
    final data = await _client.get('/territories/$id');
    return ContinentModel.fromJson(data as Map<String, dynamic>);
  }

  Future<ContinentModel> create({required String name, required List<Map<String, dynamic>> countries}) async {
    final data = await _client.post('/territories', data: {
      'name': name,
      'countries': countries,
    });
    return ContinentModel.fromJson(data as Map<String, dynamic>);
  }

  Future<ContinentModel> update(
    int id, {
    required String name,
    required List<Map<String, dynamic>> countries,
    List<int> deletedCountryIds = const [],
  }) async {
    final data = await _client.put('/territories/$id', data: {
      'name': name,
      'countries': countries,
      if (deletedCountryIds.isNotEmpty) 'deleted_countries': deletedCountryIds,
    });
    return ContinentModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> delete(int id) => _client.delete('/territories/$id');
}

final territoryRepositoryProvider = Provider<TerritoryRepository>((ref) {
  return TerritoryRepository(ref.watch(apiClientProvider));
});
