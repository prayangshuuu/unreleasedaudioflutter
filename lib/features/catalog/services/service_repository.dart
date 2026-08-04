import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_providers.dart';
import 'service_model.dart';

class ServiceRepository {
  final ApiClient _client;

  ServiceRepository(this._client);

  /// Note: `/services` only ever returns *active* services (see
  /// `ServiceApiController::index`) — there is no admin endpoint that also
  /// lists inactive ones, so that's the full list this screen can show.
  Future<List<ServiceModel>> list() async {
    final data = await _client.get('/services');
    return (data as List).map((e) => ServiceModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<ServiceModel> show(int id) async {
    final data = await _client.get('/services/$id');
    return ServiceModel.fromJson(data as Map<String, dynamic>);
  }

  Future<ServiceModel> create({
    required String title,
    required String description,
    bool isActive = true,
    String? iconPath,
  }) async {
    final fields = <String, dynamic>{
      'title': title,
      'description': description,
      'is_active': isActive ? '1' : '0',
    };

    final data = iconPath != null
        ? await _client.multipart('/services', fields: fields, files: {'icon': iconPath})
        : await _client.post('/services', data: fields);

    return ServiceModel.fromJson(data as Map<String, dynamic>);
  }

  Future<ServiceModel> update(
    int id, {
    required String title,
    required String description,
    bool isActive = true,
    String? iconPath,
  }) async {
    final fields = <String, dynamic>{
      'title': title,
      'description': description,
      'is_active': isActive ? '1' : '0',
    };

    final data = iconPath != null
        ? await _client.multipart('/services/$id', method: 'PUT', fields: fields, files: {'icon': iconPath})
        : await _client.put('/services/$id', data: fields);

    return ServiceModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> delete(int id) => _client.delete('/services/$id');

  Future<ServiceModel> toggleStatus(int id) async {
    final data = await _client.post('/services/$id/toggle-status');
    return ServiceModel.fromJson(data as Map<String, dynamic>);
  }
}

final serviceRepositoryProvider = Provider<ServiceRepository>((ref) {
  return ServiceRepository(ref.watch(apiClientProvider));
});
