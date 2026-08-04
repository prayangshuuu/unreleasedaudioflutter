import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_providers.dart';
import '../../models/paginated.dart';
import 'label_model.dart';

class LabelRepository {
  final ApiClient _client;

  LabelRepository(this._client);

  Future<Paginated<LabelModel>> list({int page = 1}) async {
    final data = await _client.get('/labels', query: {'page': page});
    return Paginated.fromJson(data as Map<String, dynamic>, LabelModel.fromJson);
  }

  Future<LabelModel> show(String id) async {
    final data = await _client.get('/labels/$id');
    return LabelModel.fromJson(data as Map<String, dynamic>);
  }

  Future<LabelModel> create(Map<String, dynamic> fields, {String? imagePath}) async {
    final data = imagePath != null
        ? await _client.multipart('/labels', fields: fields, files: {'image': imagePath})
        : await _client.post('/labels', data: fields);
    return LabelModel.fromJson(data as Map<String, dynamic>);
  }

  Future<LabelModel> update(String id, Map<String, dynamic> fields, {String? imagePath}) async {
    final data = imagePath != null
        ? await _client.multipart('/labels/$id', fields: fields, files: {'image': imagePath}, method: 'PUT')
        : await _client.put('/labels/$id', data: fields);
    return LabelModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> delete(String id) => _client.delete('/labels/$id');
}

final labelRepositoryProvider = Provider<LabelRepository>((ref) {
  return LabelRepository(ref.watch(apiClientProvider));
});

final labelDetailProvider = FutureProvider.autoDispose.family<LabelModel, String>((ref, id) {
  return ref.watch(labelRepositoryProvider).show(id);
});

/// First page of labels, used to populate lightweight pickers (video release
/// forms) — not a full directory browser.
final labelOptionsProvider = FutureProvider.autoDispose<List<LabelModel>>((ref) async {
  final page = await ref.watch(labelRepositoryProvider).list(page: 1);
  return page.items;
});
