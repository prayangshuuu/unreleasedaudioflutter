import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_providers.dart';
import '../../models/paginated.dart';
import 'smart_link_models.dart';

class SmartLinkRepository {
  final ApiClient _client;

  SmartLinkRepository(this._client);

  Future<Paginated<SmartLink>> list({int page = 1}) async {
    final data = await _client.get('/smartlinks', query: {'page': page});
    return Paginated.fromJson(data as Map<String, dynamic>, SmartLink.fromJson);
  }

  /// Admin-only.
  Future<SmartLink> create({
    required int releaseId,
    int? artistId,
    required String title,
    required String slug,
    required String status,
    String? releaseDate,
    required List<SmartLinkPlatformInput> platforms,
  }) async {
    final data = await _client.post('/smartlinks', data: {
      'release_id': releaseId,
      'artist_id': artistId,
      'title': title,
      'slug': slug,
      'status': status,
      'release_date': releaseDate,
      'platforms': platforms.map((p) => p.toJson()).toList(),
    });
    return SmartLink.fromJson(data as Map<String, dynamic>);
  }

  /// Shows a smart link with its platforms and analytics summary merged in.
  Future<SmartLink> show(int id) async {
    final data = await _client.get('/smartlinks/$id');
    return SmartLink.fromJson(data as Map<String, dynamic>);
  }

  /// Admin-only. Replaces the full platform list.
  Future<SmartLink> update(
    int id, {
    required String title,
    required String slug,
    required String status,
    String? releaseDate,
    required List<SmartLinkPlatformInput> platforms,
  }) async {
    final data = await _client.put('/smartlinks/$id', data: {
      'title': title,
      'slug': slug,
      'status': status,
      'release_date': releaseDate,
      'platforms': platforms.map((p) => p.toJson()).toList(),
    });
    return SmartLink.fromJson(data as Map<String, dynamic>);
  }

  /// Admin-only.
  Future<void> delete(int id) => _client.delete('/smartlinks/$id');

  Future<List<SmartLinkPlatformLink>> platforms(int id) async {
    final data = await _client.get('/smartlinks/$id/platforms');
    return (data as List).map((e) => SmartLinkPlatformLink.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<SmartLinkAnalytics> analytics(int id) async {
    final data = await _client.get('/smartlinks/$id/analytics');
    return SmartLinkAnalytics.fromJson(data as Map<String, dynamic>);
  }

  /// Best-effort QR code: downloads the binary PNG the backend generates for
  /// the smart link's public URL to [savePath] for local display/sharing.
  Future<void> downloadQrCode(int id, String savePath) => _client.download('/smartlinks/$id/qrcode', savePath);
}

final smartLinkRepositoryProvider = Provider<SmartLinkRepository>((ref) {
  return SmartLinkRepository(ref.watch(apiClientProvider));
});
