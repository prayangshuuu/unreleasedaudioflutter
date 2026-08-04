import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_providers.dart';
import '../../models/paginated.dart';
import 'release_models.dart';

class ReleaseRepository {
  final ApiClient _client;

  ReleaseRepository(this._client);

  Future<Paginated<ReleaseModel>> list({int page = 1, String? status}) async {
    final data = await _client.get('/releases', query: {
      'page': page,
      if (status != null && status.isNotEmpty) 'status': status,
    });
    return Paginated.fromJson(data as Map<String, dynamic>, ReleaseModel.fromJson);
  }

  Future<ReleaseModel> show(String id) async {
    final data = await _client.get('/releases/$id');
    return ReleaseModel.fromJson(data as Map<String, dynamic>);
  }

  /// Customer flow: `POST /releases` just creates a blank draft — the rest of
  /// the metadata is filled in afterwards via [updateInfo].
  Future<ReleaseModel> createDraft({String contentType = 'audio'}) async {
    final data = await _client.post('/releases', data: {'content_type': contentType});
    return ReleaseModel.fromJson(data as Map<String, dynamic>);
  }

  /// Admin flow: full creation with an explicit owner/label.
  Future<ReleaseModel> createAsAdmin({
    required String title,
    required String type,
    required int createdBy,
    required int labelId,
    int? artistId,
    String? releaseDate,
    int? languageId,
    int? primaryGenreId,
    int? secondaryGenreId,
    bool previouslyReleased = false,
    String contentType = 'audio',
  }) async {
    final data = await _client.post('/releases', data: {
      'title': title,
      'type': type,
      'created_by': createdBy,
      'label_id': labelId,
      if (artistId != null) 'artist_id': artistId,
      if (releaseDate != null) 'release_date': releaseDate,
      if (languageId != null) 'language_id': languageId,
      if (primaryGenreId != null) 'primary_genre_id': primaryGenreId,
      if (secondaryGenreId != null) 'secondary_genre_id': secondaryGenreId,
      'previously_released': previouslyReleased,
      'content_type': contentType,
    });
    return ReleaseModel.fromJson(data as Map<String, dynamic>);
  }

  /// Metadata edit form (info tab) — same required-field set applies to both
  /// customers and admins per `UpdateReleaseRequest`.
  Future<ReleaseModel> updateInfo(
    String id, {
    required String title,
    required String type,
    required String labelId,
    required String copyrightHolder,
    required int copyrightYear,
    required String productionHolder,
    required int productionYear,
    required String primaryGenreId,
    String? secondaryGenreId,
    required String languageId,
    required String releaseDate,
    bool previouslyReleased = false,
    bool autoSendToFutureStores = false,
    String? upc,
  }) async {
    final data = await _client.put('/releases/$id', data: {
      'title': title,
      'type': type,
      'label_id': labelId,
      'copyright_holder': copyrightHolder,
      'copyright_year': copyrightYear,
      'production_holder': productionHolder,
      'production_year': productionYear,
      'primary_genre_id': primaryGenreId,
      if (secondaryGenreId != null) 'secondary_genre_id': secondaryGenreId,
      'language_id': languageId,
      'release_date': releaseDate,
      'previously_released': previouslyReleased,
      'auto_send_to_future_stores': autoSendToFutureStores,
      if (upc != null && upc.isNotEmpty) 'upc': upc,
    });
    return ReleaseModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> delete(String id) => _client.delete('/releases/$id');

  Future<ReleaseModel> submit(String id) async {
    final data = await _client.post('/releases/$id/submit');
    return ReleaseModel.fromJson(data as Map<String, dynamic>);
  }

  Future<ReleaseModel> requestTakedown(String id) async {
    final data = await _client.post('/releases/$id/request-takedown');
    return ReleaseModel.fromJson(data as Map<String, dynamic>);
  }

  Future<ReleaseModel> storeArtists(String id, List<ReleaseArtistInput> artists) async {
    final data = await _client.post('/releases/$id/artists', data: {
      'release_artists': artists.map((a) => a.toJson()).toList(),
    });
    return ReleaseModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> destroyArtist(String id, String releaseArtistId) =>
      _client.delete('/releases/$id/artists/$releaseArtistId');

  /// Returns the raw created `ReleaseArtwork` row: `{id, file_path, width, height, file_size}`.
  /// Call `show(id)` again afterwards to pick up the refreshed `artwork_url`.
  Future<Map<String, dynamic>> storeArtwork(String id, String filePath) async {
    final data = await _client.multipart('/releases/$id/artwork', files: {'artwork': filePath});
    return data as Map<String, dynamic>;
  }

  Future<void> storeChecklist(
    String id, {
    required bool explicitAcknowledged,
    required bool distributionAuthorized,
    required bool namingCompliance,
  }) {
    return _client.post('/releases/$id/checklist', data: {
      'explicit_acknowledged': explicitAcknowledged,
      'distribution_authorized': distributionAuthorized,
      'naming_compliance': namingCompliance,
    });
  }

  Future<List<ExpenseModel>> expenses(String id) async {
    final data = await _client.get('/releases/$id/expenses');
    return (data as List).map((e) => ExpenseModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> storeExpense(
    String id, {
    required String type,
    required String description,
    required double amount,
    required String dateIncurred,
  }) {
    return _client.post('/releases/$id/expenses', data: {
      'type': type,
      'description': description,
      'amount': amount,
      'date_incurred': dateIncurred,
    });
  }

  Future<void> destroyExpense(String id, int expenseId) => _client.delete('/releases/$id/expenses/$expenseId');

  // ─── Admin workflow actions ────────────────────────────────────────────

  Future<ReleaseModel> approve(String id) async {
    final data = await _client.post('/releases/$id/approve');
    return ReleaseModel.fromJson(data as Map<String, dynamic>);
  }

  Future<ReleaseModel> reject(String id) async {
    final data = await _client.post('/releases/$id/reject');
    return ReleaseModel.fromJson(data as Map<String, dynamic>);
  }

  Future<ReleaseModel> markAsLive(String id) async {
    final data = await _client.post('/releases/$id/mark-as-live');
    return ReleaseModel.fromJson(data as Map<String, dynamic>);
  }

  Future<ReleaseModel> takedown(String id) async {
    final data = await _client.post('/releases/$id/takedown');
    return ReleaseModel.fromJson(data as Map<String, dynamic>);
  }

  Future<ReleaseModel> updateStatus(String id, String status) async {
    final data = await _client.put('/releases/$id/status', data: {'status': status});
    return ReleaseModel.fromJson(data as Map<String, dynamic>);
  }

  /// Admin: resolve a pending edit request. There is no list endpoint for
  /// these (the API only exposes approve/reject-by-id), so the UI collects
  /// the edit-history id manually — see `_AdminManualReviewCard`.
  Future<ReleaseModel> approveEdit(String id, String editHistoryId, {String? adminNotes}) async {
    final data = await _client.post('/releases/$id/edit-requests/$editHistoryId/approve', data: {
      if (adminNotes != null) 'admin_notes': adminNotes,
    });
    return ReleaseModel.fromJson(data as Map<String, dynamic>);
  }

  Future<ReleaseModel> rejectEdit(String id, String editHistoryId, {String? adminNotes}) async {
    final data = await _client.post('/releases/$id/edit-requests/$editHistoryId/reject', data: {
      if (adminNotes != null) 'admin_notes': adminNotes,
    });
    return ReleaseModel.fromJson(data as Map<String, dynamic>);
  }

  Future<ReleaseModel> approveTakedownRequest(String id, String editHistoryId, {String? adminNotes}) async {
    final data = await _client.post('/releases/$id/takedown-requests/$editHistoryId/approve', data: {
      if (adminNotes != null) 'admin_notes': adminNotes,
    });
    return ReleaseModel.fromJson(data as Map<String, dynamic>);
  }

  Future<ReleaseModel> approveTrackEdit(String id, String trackEditId, {String? adminNotes}) async {
    final data = await _client.post('/releases/$id/track-edits/$trackEditId/approve', data: {
      if (adminNotes != null) 'admin_notes': adminNotes,
    });
    return ReleaseModel.fromJson(data as Map<String, dynamic>);
  }

  Future<ReleaseModel> rejectTrackEdit(String id, String trackEditId, {String? adminNotes}) async {
    final data = await _client.post('/releases/$id/track-edits/$trackEditId/reject', data: {
      if (adminNotes != null) 'admin_notes': adminNotes,
    });
    return ReleaseModel.fromJson(data as Map<String, dynamic>);
  }

  // ─── Release Transfer (import) ─────────────────────────────────────────

  Future<MappedReleaseModel> transferPreview(String input) async {
    final data = await _client.post('/releases/transfer/preview', data: {'input': input});
    return MappedReleaseModel.fromJson(data as Map<String, dynamic>);
  }

  /// NOTE: the backend's `/releases/transfer/confirm` endpoint currently
  /// returns an HTTP redirect rather than JSON (it was built for the web
  /// Alpine.js form). We defensively handle a non-Map response here so the
  /// mobile UI degrades to a friendly message instead of crashing.
  Future<ReleaseModel?> transferConfirm(MappedReleaseModel mapped) async {
    final data = await _client.post('/releases/transfer/confirm', data: {
      'release': jsonEncode(mapped.toJson()),
    });
    if (data is Map<String, dynamic>) {
      return ReleaseModel.fromJson(data);
    }
    return null;
  }

  Future<Map<String, dynamic>> transferFetchTrack(String url) async {
    final data = await _client.post('/releases/transfer/fetch-track', data: {'url': url});
    return data as Map<String, dynamic>;
  }
}

final releaseRepositoryProvider = Provider<ReleaseRepository>((ref) {
  return ReleaseRepository(ref.watch(apiClientProvider));
});
