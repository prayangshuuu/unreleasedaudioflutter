/// Models for the Releases feature area.
///
/// `ReleaseModel` mirrors `ReleaseResource` (app/Http/Resources/V1/ReleaseResource.php)
/// exactly — note that resource is intentionally minimal: it does NOT return
/// `label_id`/`primary_genre_id`/`copyright_holder`/`stores`/etc,
/// only `label`/`genre` display names. `ReleaseFormScreen` works around this
/// by matching those names back against the picker lists it loads.
library;

import '../tracks/track_models.dart';

class ReleaseModel {
  final String id;
  final String title;
  final String type; // single | ep | album
  final String contentType; // audio | video
  final String status;
  final String? upc;
  final String? releaseDate;
  final String? label;
  final String? genre;
  final String? artworkUrl;
  final List<TrackModel> tracks;
  final String? createdAt;

  ReleaseModel({
    required this.id,
    required this.title,
    required this.type,
    this.contentType = 'audio',
    required this.status,
    this.upc,
    this.releaseDate,
    this.label,
    this.genre,
    this.artworkUrl,
    this.tracks = const [],
    this.createdAt,
  });

  factory ReleaseModel.fromJson(Map<String, dynamic> json) => ReleaseModel(
        id: json['id']?.toString() ?? '',
        title: json['title']?.toString() ?? 'Untitled Release',
        type: json['type']?.toString() ?? 'single',
        contentType: json['content_type']?.toString() ?? 'audio',
        status: json['status']?.toString() ?? 'draft',
        upc: json['upc']?.toString(),
        releaseDate: json['release_date']?.toString(),
        label: json['label']?.toString(),
        genre: json['genre']?.toString(),
        artworkUrl: json['artwork_url']?.toString(),
        tracks: (json['tracks'] as List?)?.map((e) => TrackModel.fromJson(e as Map<String, dynamic>)).toList() ?? const [],
        createdAt: json['created_at']?.toString(),
      );

  bool get isVideo => contentType == 'video';

  String get displayType => type == 'ep' ? 'EP' : (type.isEmpty ? '' : '${type[0].toUpperCase()}${type.substring(1)}');
}

/// Raw `Expense` model (no API Resource — see `ReleaseApiController::expenses`).
class ExpenseModel {
  final int id;
  final String type; // marketing | advance | production | other
  final String description;
  final double amount;
  final double amountRecouped;
  final bool isFullyRecouped;
  final String? dateIncurred;

  ExpenseModel({
    required this.id,
    required this.type,
    required this.description,
    required this.amount,
    this.amountRecouped = 0,
    this.isFullyRecouped = false,
    this.dateIncurred,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) => ExpenseModel(
        id: json['id'] is int ? json['id'] as int : int.tryParse(json['id']?.toString() ?? '') ?? 0,
        type: json['type']?.toString() ?? 'other',
        description: json['description']?.toString() ?? '',
        amount: double.tryParse(json['amount']?.toString() ?? '') ?? 0,
        amountRecouped: double.tryParse(json['amount_recouped']?.toString() ?? '') ?? 0,
        isFullyRecouped: json['is_fully_recouped'] as bool? ?? false,
        dateIncurred: json['date_incurred']?.toString(),
      );

  bool get canDelete => amountRecouped <= 0;
}

/// A row for the release_artists[] array sent to `storeArtists`.
class ReleaseArtistInput {
  final String artistId;
  final String artistName;
  String role; // primary | featuring | remixer

  ReleaseArtistInput({required this.artistId, required this.artistName, this.role = 'primary'});

  Map<String, dynamic> toJson() => {'artist_id': artistId, 'role': role};
}

const releaseTypes = ['single', 'ep', 'album'];
const releaseAdminStatuses = ['draft', 'submitted', 'approved', 'live', 'rejected', 'takedown'];
const expenseTypes = ['marketing', 'advance', 'production', 'other'];
const releaseArtistRoles = ['primary', 'featuring', 'remixer'];

/// ─── Release Transfer (import from Spotify / Apple Music) ──────────────────
/// Mirrors `App\Services\ReleaseTransfer\MappedRelease` / `MappedTrack`.

class MappedTrackModel {
  final String title;
  final String? isrc;
  final int trackNumber;
  final bool explicit;
  final int durationMs;
  final List<dynamic> artists;
  final List<dynamic> credits;

  MappedTrackModel({
    required this.title,
    this.isrc,
    required this.trackNumber,
    this.explicit = false,
    this.durationMs = 0,
    this.artists = const [],
    this.credits = const [],
  });

  factory MappedTrackModel.fromJson(Map<String, dynamic> json) => MappedTrackModel(
        title: json['title']?.toString() ?? 'Untitled Track',
        isrc: json['isrc']?.toString(),
        trackNumber: json['track_number'] is int ? json['track_number'] as int : int.tryParse(json['track_number']?.toString() ?? '') ?? 1,
        explicit: json['explicit'] as bool? ?? false,
        durationMs: json['duration_ms'] is int ? json['duration_ms'] as int : int.tryParse(json['duration_ms']?.toString() ?? '') ?? 0,
        artists: json['artists'] as List? ?? const [],
        credits: json['credits'] as List? ?? const [],
      );

  Map<String, dynamic> toJson() => {
        'title': title,
        'isrc': isrc,
        'track_number': trackNumber,
        'explicit': explicit,
        'duration_ms': durationMs,
        'artists': artists,
        'credits': credits,
      };

  String get durationFormatted {
    final total = (durationMs / 1000).round();
    final mins = total ~/ 60;
    final secs = total % 60;
    return '$mins:${secs.toString().padLeft(2, '0')}';
  }
}

class MappedReleaseModel {
  final String title;
  final List<dynamic> artists;
  final String? label;
  final String? copyrightHolder;
  final int? copyrightYear;
  final String? productionHolder;
  final int? productionYear;
  final String? upc;
  final String? artworkUrl;
  final String source;
  final List<MappedTrackModel> tracks;

  MappedReleaseModel({
    required this.title,
    this.artists = const [],
    this.label,
    this.copyrightHolder,
    this.copyrightYear,
    this.productionHolder,
    this.productionYear,
    this.upc,
    this.artworkUrl,
    this.source = 'spotify',
    this.tracks = const [],
  });

  factory MappedReleaseModel.fromJson(Map<String, dynamic> json) => MappedReleaseModel(
        title: json['title']?.toString() ?? 'Untitled Release',
        artists: json['artists'] as List? ?? const [],
        label: json['label']?.toString(),
        copyrightHolder: json['copyright_holder']?.toString(),
        copyrightYear: json['copyright_year'] is int ? json['copyright_year'] as int : int.tryParse(json['copyright_year']?.toString() ?? ''),
        productionHolder: json['production_holder']?.toString(),
        productionYear: json['production_year'] is int ? json['production_year'] as int : int.tryParse(json['production_year']?.toString() ?? ''),
        upc: json['upc']?.toString(),
        artworkUrl: json['artwork_url']?.toString(),
        source: json['source']?.toString() ?? 'spotify',
        tracks: (json['tracks'] as List?)?.map((e) => MappedTrackModel.fromJson(e as Map<String, dynamic>)).toList() ?? const [],
      );

  Map<String, dynamic> toJson() => {
        'title': title,
        'artists': artists,
        'label': label,
        'copyright_holder': copyrightHolder,
        'copyright_year': copyrightYear,
        'production_holder': productionHolder,
        'production_year': productionYear,
        'upc': upc,
        'artwork_url': artworkUrl,
        'source': source,
        'tracks': tracks.map((t) => t.toJson()).toList(),
      };

  /// Best-effort display name per artist entry (string or `{name: ...}` map).
  static String artistName(dynamic entry) => entry is Map ? (entry['name']?.toString() ?? '') : entry.toString();
}
