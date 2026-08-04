/// Models for the Tracks + Track Licenses feature area.
///
/// Field names mirror `TrackResource` (app/Http/Resources/V1/TrackResource.php)
/// exactly for the fields that resource actually serializes. Several fields
/// editable via `UpdateTrackRequest` (copyright_holder, copyright_year,
/// has_license, lyrics, audio_*) are NOT returned by `TrackResource`, so this
/// model can't be pre-filled with them from a GET response — see
/// `TrackFormScreen` for how that gap is handled.
library;

/// A credit line for an artist attached to a track (`trackArtists` relation).
class TrackArtistCredit {
  final String artistId;
  final String name;
  final String role;

  TrackArtistCredit({required this.artistId, required this.name, required this.role});

  factory TrackArtistCredit.fromJson(Map<String, dynamic> json) => TrackArtistCredit(
        artistId: json['artist_id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        role: json['role']?.toString() ?? '',
      );
}

class TrackModel {
  final String id;
  final String title;
  final String? mixVersion;
  final String? isrc;
  final int? duration;
  final bool explicit;
  final List<TrackArtistCredit> artists;

  TrackModel({
    required this.id,
    required this.title,
    this.mixVersion,
    this.isrc,
    this.duration,
    this.explicit = false,
    this.artists = const [],
  });

  factory TrackModel.fromJson(Map<String, dynamic> json) => TrackModel(
        id: json['id']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        mixVersion: json['mix_version']?.toString(),
        isrc: json['isrc']?.toString(),
        duration: json['duration'] is num ? (json['duration'] as num).toInt() : int.tryParse(json['duration']?.toString() ?? ''),
        explicit: json['explicit'] as bool? ?? false,
        artists: (json['artists'] as List?)
                ?.map((e) => TrackArtistCredit.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
      );

  String get primaryArtistName =>
      artists.firstWhere((a) => a.role == 'Primary' || a.role == 'primary', orElse: () => artists.isNotEmpty ? artists.first : TrackArtistCredit(artistId: '', name: '', role: '')).name;
}

/// A row for the track_artists[] array sent to store/update endpoints.
class TrackArtistInput {
  String artistId;
  String artistName;
  String role; // primary | featuring | remixer

  TrackArtistInput({required this.artistId, required this.artistName, this.role = 'primary'});

  Map<String, dynamic> toJson() => {'artist_id': artistId, 'role': role};
}

/// A row for the credits[] array sent to store/update endpoints.
class TrackCreditInput {
  String creditRoleId;
  String creditRoleLabel;
  String contributorName;

  TrackCreditInput({required this.creditRoleId, required this.creditRoleLabel, this.contributorName = ''});

  Map<String, dynamic> toJson() => {'credit_role_id': creditRoleId, 'contributor_name': contributorName};
}

/// `TrackSplit` — royalty split row. There is no GET endpoint for current
/// splits (only `PUT .../splits`, which fully replaces them), so this is only
/// ever populated from the response of an update call, never pre-loaded.
class TrackSplitModel {
  final int? id;
  final int userId;
  final double percentage;
  final String role;

  TrackSplitModel({this.id, required this.userId, required this.percentage, this.role = 'Artist'});

  factory TrackSplitModel.fromJson(Map<String, dynamic> json) => TrackSplitModel(
        id: json['id'] is int ? json['id'] as int : int.tryParse(json['id']?.toString() ?? ''),
        userId: json['user_id'] is int ? json['user_id'] as int : int.tryParse(json['user_id']?.toString() ?? '') ?? 0,
        percentage: (json['percentage'] is num)
            ? (json['percentage'] as num).toDouble()
            : double.tryParse(json['percentage']?.toString() ?? '') ?? 0,
        role: json['role']?.toString() ?? 'Artist',
      );

  Map<String, dynamic> toJson() => {'user_id': userId, 'percentage': percentage, 'role': role};
}

/// Raw `TrackLicense` model (no API Resource wraps it — see
/// `TrackLicenseApiController`), so these keys are the literal DB columns.
class TrackLicenseModel {
  final int id;
  final int trackId;
  final String type; // exclusive | non-exclusive | leased
  final String? filePath;
  final String? originalName;
  final int? fileSize;
  final String? terms;
  final String status; // pending | active | expired | revoked
  final String? expiresAt;

  TrackLicenseModel({
    required this.id,
    required this.trackId,
    required this.type,
    this.filePath,
    this.originalName,
    this.fileSize,
    this.terms,
    required this.status,
    this.expiresAt,
  });

  factory TrackLicenseModel.fromJson(Map<String, dynamic> json) => TrackLicenseModel(
        id: json['id'] is int ? json['id'] as int : int.tryParse(json['id']?.toString() ?? '') ?? 0,
        trackId: json['track_id'] is int ? json['track_id'] as int : int.tryParse(json['track_id']?.toString() ?? '') ?? 0,
        type: json['type']?.toString() ?? 'non-exclusive',
        filePath: json['file_path']?.toString(),
        originalName: json['original_name']?.toString(),
        fileSize: json['file_size'] is int ? json['file_size'] as int : int.tryParse(json['file_size']?.toString() ?? ''),
        terms: json['terms']?.toString(),
        status: json['status']?.toString() ?? 'pending',
        expiresAt: json['expires_at']?.toString(),
      );
}

const trackArtistRoles = ['primary', 'featuring', 'remixer'];
const trackLicenseTypes = ['exclusive', 'non-exclusive', 'leased'];
const trackLicenseStatuses = ['pending', 'active', 'expired', 'revoked'];
