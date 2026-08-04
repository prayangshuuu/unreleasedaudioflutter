import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_providers.dart';
import '../../models/paginated.dart';
import 'download_models.dart';

class DownloadRepository {
  final ApiClient _client;

  DownloadRepository(this._client);

  Future<Paginated<UserDownload>> list({int page = 1}) async {
    final data = await _client.get('/downloads', query: {'page': page});
    return Paginated.fromJson(data as Map<String, dynamic>, UserDownload.fromJson);
  }

  /// Binary file retrieval is handled by the shared `downloadAndOpen` helper
  /// directly against `/downloads/{id}` — no wrapper needed here.
  Future<void> delete(int id) => _client.delete('/downloads/$id');
}

final downloadRepositoryProvider = Provider<DownloadRepository>((ref) {
  return DownloadRepository(ref.watch(apiClientProvider));
});
