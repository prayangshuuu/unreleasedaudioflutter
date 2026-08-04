import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_providers.dart';
import '../../models/paginated.dart';
import 'track_models.dart';

class TrackRepository {
  final ApiClient _client;

  TrackRepository(this._client);

  Future<Paginated<TrackModel>> list({int page = 1, String? releaseId}) async {
    final data = await _client.get('/tracks', query: {
      'page': page,
      if (releaseId != null && releaseId.isNotEmpty) 'release': releaseId,
    });
    return Paginated.fromJson(data as Map<String, dynamic>, TrackModel.fromJson);
  }

  Future<TrackModel> show(String id) async {
    final data = await _client.get('/tracks/$id');
    return TrackModel.fromJson(data as Map<String, dynamic>);
  }

  Future<TrackModel> create(
    String releaseId, {
    required String title,
    String? mixVersion,
    required String copyrightHolder,
    required int copyrightYear,
    String? isrc,
    bool explicit = false,
    String? lyrics,
    required String audioPath,
    required List<TrackArtistInput> trackArtists,
    required List<TrackCreditInput> credits,
  }) async {
    final data = await _client.multipart(
      '/releases/$releaseId/tracks',
      files: {'audio': audioPath},
      fields: {
        'title': title,
        if (mixVersion != null && mixVersion.isNotEmpty) 'mix_version': mixVersion,
        'copyright_holder': copyrightHolder,
        'copyright_year': copyrightYear,
        if (isrc != null && isrc.isNotEmpty) 'isrc': isrc,
        'explicit': explicit,
        if (lyrics != null && lyrics.isNotEmpty) 'lyrics': lyrics,
        'track_artists': trackArtists.map((a) => a.toJson()).toList(),
        'credits': credits.map((c) => c.toJson()).toList(),
      },
    );
    return TrackModel.fromJson(data as Map<String, dynamic>);
  }

  /// `copyright_holder`/`copyright_year`/`has_license`/`lyrics` are required
  /// by `UpdateTrackRequest` on every update but are never returned by
  /// `TrackResource`, so `TrackFormScreen` always asks for them fresh rather
  /// than trying to pre-fill from a GET response.
  Future<TrackModel> update(
    String id, {
    required String title,
    String? mixVersion,
    required String copyrightHolder,
    required int copyrightYear,
    String? isrc,
    bool explicit = false,
    bool hasLicense = false,
    String? lyrics,
    String? audioPath,
    List<String> licenseFilePaths = const [],
    required List<TrackArtistInput> trackArtists,
    required List<TrackCreditInput> credits,
  }) async {
    final data = await _client.multipart(
      '/tracks/$id',
      method: 'PUT',
      files: {if (audioPath != null) 'audio': audioPath},
      multiFiles: {if (licenseFilePaths.isNotEmpty) 'licenses[]': licenseFilePaths},
      fields: {
        'title': title,
        if (mixVersion != null && mixVersion.isNotEmpty) 'mix_version': mixVersion,
        'copyright_holder': copyrightHolder,
        'copyright_year': copyrightYear,
        if (isrc != null && isrc.isNotEmpty) 'isrc': isrc,
        'explicit': explicit,
        'has_license': hasLicense,
        if (lyrics != null && lyrics.isNotEmpty) 'lyrics': lyrics,
        'track_artists': trackArtists.map((a) => a.toJson()).toList(),
        'credits': credits.map((c) => c.toJson()).toList(),
      },
    );
    return TrackModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> delete(String id) => _client.delete('/tracks/$id');

  /// Admin-only: assign/change ISRC.
  Future<TrackModel> updateIsrc(String id, String? isrc) async {
    final data = await _client.patch('/tracks/$id/isrc', data: {'isrc': isrc});
    return TrackModel.fromJson(data as Map<String, dynamic>);
  }

  /// Bulk-update the `has_license` flag + append license documents.
  Future<void> updateLicensesBulk(String id, {required bool hasLicense, List<String> licenseFilePaths = const []}) {
    return _client.multipart(
      '/tracks/$id/licenses/bulk',
      fields: {'has_license': hasLicense},
      multiFiles: {if (licenseFilePaths.isNotEmpty) 'licenses[]': licenseFilePaths},
    );
  }

  /// Fully replaces the track's royalty splits. There is no read endpoint for
  /// the current splits, so callers should treat this as a "set", not a
  /// "patch" — see `TrackSplitModel` doc comment.
  Future<List<TrackSplitModel>> updateSplits(String id, List<TrackSplitModel> splits) async {
    final data = await _client.put('/tracks/$id/splits', data: {
      'splits': splits.map((s) => s.toJson()).toList(),
    });
    final map = data as Map<String, dynamic>;
    final rawSplits = (map['splits'] as List?) ?? const [];
    return rawSplits.map((e) => TrackSplitModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  // ─── Track Licenses ─────────────────────────────────────────────────────

  Future<List<TrackLicenseModel>> licenses(String trackId) async {
    final data = await _client.get('/tracks/$trackId/license-records');
    return (data as List).map((e) => TrackLicenseModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<TrackLicenseModel> createLicense(
    String trackId, {
    required String type,
    String? terms,
    required String status,
    String? expiresAt,
    String? licenseFilePath,
  }) async {
    final data = await _client.multipart(
      '/tracks/$trackId/license-records',
      files: {if (licenseFilePath != null) 'license_file': licenseFilePath},
      fields: {
        'type': type,
        if (terms != null && terms.isNotEmpty) 'terms': terms,
        'status': status,
        if (expiresAt != null && expiresAt.isNotEmpty) 'expires_at': expiresAt,
      },
    );
    return TrackLicenseModel.fromJson(data as Map<String, dynamic>);
  }

  Future<TrackLicenseModel> updateLicense(
    String trackId,
    int licenseId, {
    required String type,
    String? terms,
    required String status,
    String? expiresAt,
    String? licenseFilePath,
  }) async {
    final data = await _client.multipart(
      '/tracks/$trackId/license-records/$licenseId',
      method: 'PUT',
      files: {if (licenseFilePath != null) 'license_file': licenseFilePath},
      fields: {
        'type': type,
        if (terms != null && terms.isNotEmpty) 'terms': terms,
        'status': status,
        if (expiresAt != null && expiresAt.isNotEmpty) 'expires_at': expiresAt,
      },
    );
    return TrackLicenseModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deleteLicense(String trackId, int licenseId) =>
      _client.delete('/tracks/$trackId/license-records/$licenseId');

  String licensePdfPath(String trackId, int licenseId) => '/tracks/$trackId/license-records/$licenseId/pdf';
}

final trackRepositoryProvider = Provider<TrackRepository>((ref) {
  return TrackRepository(ref.watch(apiClientProvider));
});
