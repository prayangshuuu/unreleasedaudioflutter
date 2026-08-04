import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_providers.dart';
import 'store_model.dart';

class StoreRepository {
  final ApiClient _client;

  StoreRepository(this._client);

  Future<List<StoreModel>> list() async {
    final data = await _client.get('/stores');
    return (data as List).map((e) => StoreModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<StoreModel> show(String id) async {
    final data = await _client.get('/stores/$id');
    return StoreModel.fromJson(data as Map<String, dynamic>);
  }

  Future<StoreModel> create({
    required String name,
    String? description,
    bool supportsDownload = false,
    bool supportsStreaming = false,
    bool active = true,
    required int goLiveDays,
    String? logoPath,
  }) async {
    final fields = <String, dynamic>{
      'name': name,
      if (description != null) 'description': description,
      'supports_download': supportsDownload ? '1' : '0',
      'supports_streaming': supportsStreaming ? '1' : '0',
      'active': active ? '1' : '0',
      'go_live_days': goLiveDays.toString(),
    };

    final data = logoPath != null
        ? await _client.multipart('/stores', fields: fields, files: {'logo': logoPath})
        : await _client.post('/stores', data: fields);

    return StoreModel.fromJson(data as Map<String, dynamic>);
  }

  Future<StoreModel> update(
    String id, {
    required String name,
    String? description,
    bool supportsDownload = false,
    bool supportsStreaming = false,
    bool active = true,
    required int goLiveDays,
    String? logoPath,
  }) async {
    final fields = <String, dynamic>{
      'name': name,
      if (description != null) 'description': description,
      'supports_download': supportsDownload ? '1' : '0',
      'supports_streaming': supportsStreaming ? '1' : '0',
      'active': active ? '1' : '0',
      'go_live_days': goLiveDays.toString(),
    };

    final data = logoPath != null
        ? await _client.multipart('/stores/$id', method: 'PUT', fields: fields, files: {'logo': logoPath})
        : await _client.put('/stores/$id', data: fields);

    return StoreModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> delete(String id) => _client.delete('/stores/$id');
}

final storeRepositoryProvider = Provider<StoreRepository>((ref) {
  return StoreRepository(ref.watch(apiClientProvider));
});
