import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_providers.dart';
import '../../models/paginated.dart';
import 'video_release_model.dart';

class VideoReleaseRepository {
  final ApiClient _client;

  VideoReleaseRepository(this._client);

  /// Admin: list video releases, optionally filtered by status.
  Future<Paginated<VideoReleaseModel>> list({int page = 1, String? status}) async {
    final data = await _client.get('/video-releases', query: {
      'page': page,
      if (status != null && status.isNotEmpty) 'status': status,
    });
    return Paginated.fromJson(data as Map<String, dynamic>, VideoReleaseModel.fromJson);
  }

  /// Get a video release's detail, nested under its parent release.
  Future<VideoReleaseModel> show(String releaseId) async {
    final data = await _client.get('/releases/$releaseId/video');
    return VideoReleaseModel.fromJson(data as Map<String, dynamic>);
  }

  /// Admin: create a video release directly (title/type/created_by/label_id required).
  Future<VideoReleaseModel> adminCreate(Map<String, dynamic> fields) async {
    final data = await _client.post('/video-releases', data: fields);
    return VideoReleaseModel.fromJson(data as Map<String, dynamic>);
  }

  /// Customer: tab-based update ('info' | 'credits' | 'rights') of the video release.
  Future<VideoReleaseModel> updateTab(String releaseId, String tab, Map<String, dynamic> fields) async {
    final data = await _client.put('/releases/$releaseId/video', data: {'tab': tab, ...fields});
    return VideoReleaseModel.fromJson(data as Map<String, dynamic>);
  }

  /// Admin: update core release metadata (title, copyright/production info, UPC, ...).
  Future<VideoReleaseModel> adminUpdateMetadata(String releaseId, Map<String, dynamic> fields) async {
    final data = await _client.put('/video-releases/$releaseId', data: fields);
    return VideoReleaseModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> storeArtist(String releaseId, {required String artistId, required String role}) {
    return _client.post('/releases/$releaseId/video/artists', data: {'artist_id': artistId, 'role': role});
  }

  Future<void> destroyArtist(String releaseId, String releaseArtistId) {
    return _client.delete('/releases/$releaseId/video/artists/$releaseArtistId');
  }

  /// Uploads whichever of video/thumbnail/subtitle file paths are provided.
  Future<VideoReleaseModel> storeAssets(
    String releaseId, {
    String? videoPath,
    String? thumbnailPath,
    String? subtitlePath,
  }) async {
    final files = <String, String>{
      if (videoPath != null) 'video_file': videoPath,
      if (thumbnailPath != null) 'thumbnail_file': thumbnailPath,
      if (subtitlePath != null) 'subtitle_file': subtitlePath,
    };
    final data = await _client.multipart('/releases/$releaseId/video/assets', files: files);
    return VideoReleaseModel.fromJson(data as Map<String, dynamic>);
  }

  Future<VideoReleaseModel> submit(String releaseId) async {
    final data = await _client.post('/releases/$releaseId/video/submit');
    return VideoReleaseModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> delete(String releaseId) => _client.delete('/releases/$releaseId/video');

  Future<VideoReleaseModel> updateStatus(String releaseId, String status, {String? rejectionReason}) async {
    final data = await _client.post('/video-releases/$releaseId/status', data: {
      'status': status,
      if (rejectionReason != null && rejectionReason.isNotEmpty) 'rejection_reason': rejectionReason,
    });
    return VideoReleaseModel.fromJson(data as Map<String, dynamic>);
  }

  Future<VideoReleaseModel> updateAdminFields(String releaseId, Map<String, dynamic> fields) async {
    final data = await _client.post('/video-releases/$releaseId/admin-fields', data: fields);
    return VideoReleaseModel.fromJson(data as Map<String, dynamic>);
  }
}

final videoReleaseRepositoryProvider = Provider<VideoReleaseRepository>((ref) {
  return VideoReleaseRepository(ref.watch(apiClientProvider));
});

final videoReleaseDetailProvider = FutureProvider.autoDispose.family<VideoReleaseModel, String>((ref, id) {
  return ref.watch(videoReleaseRepositoryProvider).show(id);
});
