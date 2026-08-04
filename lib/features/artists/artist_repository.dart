import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_providers.dart';
import '../../models/paginated.dart';
import 'artist_model.dart';

class ArtistRepository {
  final ApiClient _client;

  ArtistRepository(this._client);

  Future<Paginated<ArtistModel>> list({int page = 1}) async {
    final data = await _client.get('/artists', query: {'page': page});
    return Paginated.fromJson(data as Map<String, dynamic>, ArtistModel.fromJson);
  }

  Future<ArtistModel> show(String id) async {
    final data = await _client.get('/artists/$id');
    return ArtistModel.fromJson(data as Map<String, dynamic>);
  }

  Future<ArtistModel> create(Map<String, dynamic> fields) async {
    final data = await _client.post('/artists', data: fields);
    return ArtistModel.fromJson(data as Map<String, dynamic>);
  }

  /// Minimal quick-create (e.g. from a Spotify-search-style flow). Only
  /// `name` is required; `spotify_id`/`image_url`/`owner_id` are optional.
  Future<ArtistModel> quickCreate({
    required String name,
    String? spotifyId,
    String? imageUrl,
    int? ownerId,
  }) async {
    final data = await _client.post('/artists/quick-create', data: {
      'name': name,
      if (spotifyId != null && spotifyId.isNotEmpty) 'spotify_id': spotifyId,
      if (imageUrl != null && imageUrl.isNotEmpty) 'image_url': imageUrl,
      if (ownerId != null) 'owner_id': ownerId,
    });
    return ArtistModel.fromJson(data as Map<String, dynamic>);
  }

  Future<ArtistModel> update(String id, Map<String, dynamic> fields) async {
    final data = await _client.put('/artists/$id', data: fields);
    return ArtistModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> delete(String id) => _client.delete('/artists/$id');
}

final artistRepositoryProvider = Provider<ArtistRepository>((ref) {
  return ArtistRepository(ref.watch(apiClientProvider));
});

final artistDetailProvider = FutureProvider.autoDispose.family<ArtistModel, String>((ref, id) {
  return ref.watch(artistRepositoryProvider).show(id);
});

/// First page of artists, used to populate lightweight pickers (video release
/// artist-credit forms) — not a full directory browser.
final artistOptionsProvider = FutureProvider.autoDispose<List<ArtistModel>>((ref) async {
  final page = await ref.watch(artistRepositoryProvider).list(page: 1);
  return page.items;
});
