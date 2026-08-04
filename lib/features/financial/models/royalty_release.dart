import 'parsing.dart';
import 'royalty_entry.dart' show kRoyaltyMonths;

/// A release option for the admin royalty-entry release picker — a subset of
/// `ReleaseResource` fields (the royalty endpoints only ever need
/// id/title/label/status for the picker list).
class RoyaltyReleaseOption {
  final String id;
  final String title;
  final String? type;
  final String? status;
  final String? label;
  final String? releaseDate;

  RoyaltyReleaseOption({
    required this.id,
    required this.title,
    this.type,
    this.status,
    this.label,
    this.releaseDate,
  });

  factory RoyaltyReleaseOption.fromJson(Map<String, dynamic> json) {
    return RoyaltyReleaseOption(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Untitled',
      type: json['type']?.toString(),
      status: json['status']?.toString(),
      label: json['label']?.toString(),
      releaseDate: json['release_date']?.toString(),
    );
  }
}

/// A track belonging to a release, as returned inside the royalty
/// entry-form-data payload (`GET /admin/financial/create/{releasePublicId}`).
///
/// NOTE: the backend's `ReleaseResource` exposes the track's *public* id
/// under the `id` key. The `store` endpoint keys its `royalties` payload by
/// track array index using whatever identifier this form supplies — we pass
/// this same `id` straight through, matching the documented API contract.
class RoyaltyTrackOption {
  final String id;
  final String title;

  RoyaltyTrackOption({required this.id, required this.title});

  factory RoyaltyTrackOption.fromJson(Map<String, dynamic> json) {
    return RoyaltyTrackOption(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Untitled track',
    );
  }
}

/// Existing per-track royalty values, keyed by internal track id
/// (`existing_entries[].track_id` in the API response).
class ExistingRoyaltyEntry {
  final String trackId;
  final Map<String, double> months;
  final Map<String, int> streams;

  ExistingRoyaltyEntry({required this.trackId, required this.months, required this.streams});

  factory ExistingRoyaltyEntry.fromJson(Map<String, dynamic> json) {
    final monthsJson = json['months'] as Map<String, dynamic>? ?? const {};
    final streamsJson = json['streams'] as Map<String, dynamic>? ?? const {};
    return ExistingRoyaltyEntry(
      trackId: json['track_id']?.toString() ?? '',
      months: {for (final m in kRoyaltyMonths) m: asDouble(monthsJson[m])},
      streams: {for (final m in kRoyaltyMonths) m: asInt(streamsJson['${m}_streams'] ?? streamsJson[m])},
    );
  }
}

/// Full form-data payload for `GET /admin/financial/create/{releasePublicId}`.
class RoyaltyEntryFormData {
  final String releaseId;
  final String releaseTitle;
  final List<RoyaltyTrackOption> tracks;
  final List<int> years;
  final int selectedYear;
  final List<ExistingRoyaltyEntry> existingEntries;

  RoyaltyEntryFormData({
    required this.releaseId,
    required this.releaseTitle,
    required this.tracks,
    required this.years,
    required this.selectedYear,
    required this.existingEntries,
  });

  factory RoyaltyEntryFormData.fromJson(Map<String, dynamic> json) {
    final releaseJson = (json['release'] as Map).cast<String, dynamic>();
    return RoyaltyEntryFormData(
      releaseId: releaseJson['id']?.toString() ?? '',
      releaseTitle: releaseJson['title']?.toString() ?? 'Untitled',
      tracks: ((releaseJson['tracks'] as List?) ?? const [])
          .map((e) => RoyaltyTrackOption.fromJson((e as Map).cast<String, dynamic>()))
          .toList(),
      years: (json['years'] as List? ?? const []).map((e) => asInt(e)).toList(),
      selectedYear: asInt(json['selected_year']),
      existingEntries: (json['existing_entries'] as List? ?? const [])
          .map((e) => ExistingRoyaltyEntry.fromJson((e as Map).cast<String, dynamic>()))
          .toList(),
    );
  }
}
