import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_providers.dart';
import 'genre_model.dart';

class GenreRepository {
  final ApiClient _client;

  GenreRepository(this._client);

  Future<List<GenreModel>> list() async {
    final data = await _client.get('/genres');
    return (data as List).map((e) => GenreModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<GenreModel> show(int id) async {
    final data = await _client.get('/genres/$id');
    return GenreModel.fromJson(data as Map<String, dynamic>);
  }

  Future<GenreModel> create({required String name, required List<Map<String, dynamic>> subgenres}) async {
    final data = await _client.post('/genres', data: {
      'name': name,
      'subgenres': subgenres,
    });
    return GenreModel.fromJson(data as Map<String, dynamic>);
  }

  Future<GenreModel> update(
    int id, {
    required String name,
    required List<Map<String, dynamic>> subgenres,
    List<int> deletedSubgenreIds = const [],
  }) async {
    final data = await _client.put('/genres/$id', data: {
      'name': name,
      'subgenres': subgenres,
      if (deletedSubgenreIds.isNotEmpty) 'deleted_subgenres': deletedSubgenreIds,
    });
    return GenreModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> delete(int id) => _client.delete('/genres/$id');
}

final genreRepositoryProvider = Provider<GenreRepository>((ref) {
  return GenreRepository(ref.watch(apiClientProvider));
});
