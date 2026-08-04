import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_providers.dart';
import 'language_model.dart';

class LanguageRepository {
  final ApiClient _client;

  LanguageRepository(this._client);

  Future<List<LanguageModel>> list() async {
    final data = await _client.get('/languages');
    return (data as List).map((e) => LanguageModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<LanguageModel> create({required String name}) async {
    final data = await _client.post('/languages', data: {'name': name});
    return LanguageModel.fromJson(data as Map<String, dynamic>);
  }

  Future<LanguageModel> update(int id, {required String name}) async {
    final data = await _client.put('/languages/$id', data: {'name': name});
    return LanguageModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> delete(int id) => _client.delete('/languages/$id');
}

final languageRepositoryProvider = Provider<LanguageRepository>((ref) {
  return LanguageRepository(ref.watch(apiClientProvider));
});
