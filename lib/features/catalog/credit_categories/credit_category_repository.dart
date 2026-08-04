import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_providers.dart';
import 'credit_category_model.dart';

class CreditCategoryRepository {
  final ApiClient _client;

  CreditCategoryRepository(this._client);

  Future<List<CreditCategoryModel>> list() async {
    final data = await _client.get('/credit-categories');
    return (data as List).map((e) => CreditCategoryModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<CreditCategoryModel> show(int id) async {
    final data = await _client.get('/credit-categories/$id');
    return CreditCategoryModel.fromJson(data as Map<String, dynamic>);
  }

  Future<CreditCategoryModel> create({required String name, required List<Map<String, dynamic>> roles}) async {
    final data = await _client.post('/credit-categories', data: {
      'name': name,
      'roles': roles,
    });
    return CreditCategoryModel.fromJson(data as Map<String, dynamic>);
  }

  Future<CreditCategoryModel> update(
    int id, {
    required String name,
    required List<Map<String, dynamic>> roles,
    List<int> deletedRoleIds = const [],
  }) async {
    final data = await _client.put('/credit-categories/$id', data: {
      'name': name,
      'roles': roles,
      if (deletedRoleIds.isNotEmpty) 'deleted_roles': deletedRoleIds,
    });
    return CreditCategoryModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> delete(int id) => _client.delete('/credit-categories/$id');
}

final creditCategoryRepositoryProvider = Provider<CreditCategoryRepository>((ref) {
  return CreditCategoryRepository(ref.watch(apiClientProvider));
});
