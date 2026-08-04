import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_providers.dart';
import '../../models/paginated.dart';
import 'api_token_models.dart';

/// Wraps `/api-tokens` — self-service Sanctum token management for the
/// authenticated user. The backend does not paginate `index` (it returns a
/// plain array), so [list] wraps the full result via `Paginated.fromList`.
class ApiTokenRepository {
  final ApiClient _client;

  ApiTokenRepository(this._client);

  Future<Paginated<ApiToken>> list({int page = 1}) async {
    final data = await _client.get('/api-tokens');
    return Paginated.fromList(data as List<dynamic>, ApiToken.fromJson);
  }

  /// [expiresInDays] must be one of '30', '60', '90' (backend `Rule::in`).
  /// Returns the raw response map, which includes `plain_text_token` —
  /// available only in this response, never again afterwards.
  Future<Map<String, dynamic>> create({required String name, required String expiresInDays}) async {
    final data = await _client.post('/api-tokens', data: {
      'name': name,
      'expires_at': expiresInDays,
    });
    return data as Map<String, dynamic>;
  }

  Future<void> delete(int id) => _client.delete('/api-tokens/$id');
}

final apiTokenRepositoryProvider = Provider<ApiTokenRepository>((ref) {
  return ApiTokenRepository(ref.watch(apiClientProvider));
});
