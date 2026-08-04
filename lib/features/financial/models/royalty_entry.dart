import 'parsing.dart';

const kRoyaltyMonths = ['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'];
const kRoyaltyMonthLabels = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// A single royalty statement line (one release/track/year) — mirrors
/// `RoyaltyEntryResource`.
class RoyaltyEntry {
  final int id;
  final int year;
  final RefSummary? release;
  final RefSummary? track;
  final Map<String, double> months;
  final Map<String, int> monthStreams;
  final double total;
  final int totalStreams;
  final bool isSubmitted;
  final String? submittedAt;
  final String? createdAt;

  RoyaltyEntry({
    required this.id,
    required this.year,
    this.release,
    this.track,
    required this.months,
    required this.monthStreams,
    required this.total,
    required this.totalStreams,
    required this.isSubmitted,
    this.submittedAt,
    this.createdAt,
  });

  factory RoyaltyEntry.fromJson(Map<String, dynamic> json) {
    final monthsJson = json['months'] as Map<String, dynamic>? ?? const {};
    final streamsJson = json['month_streams'] as Map<String, dynamic>? ?? const {};

    return RoyaltyEntry(
      id: asInt(json['id']),
      year: asInt(json['year']),
      release: RefSummary.fromJsonOrNull(json['release']),
      track: RefSummary.fromJsonOrNull(json['track']),
      months: {for (final m in kRoyaltyMonths) m: asDouble(monthsJson[m])},
      monthStreams: {for (final m in kRoyaltyMonths) m: asInt(streamsJson[m])},
      total: asDouble(json['total']),
      totalStreams: asInt(json['total_streams']),
      isSubmitted: json['is_submitted'] as bool? ?? false,
      submittedAt: json['submitted_at']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }
}

/// Monthly stream/earnings analytics shape shared by the creator and admin
/// analytics endpoints.
class RoyaltyAnalytics {
  final int selectedYear;
  final List<int> years;
  final List<String> monthLabels;
  final List<int> streamData;
  final List<double> earningsData;

  RoyaltyAnalytics({
    required this.selectedYear,
    required this.years,
    required this.monthLabels,
    required this.streamData,
    required this.earningsData,
  });

  factory RoyaltyAnalytics.fromJson(Map<String, dynamic> json) {
    return RoyaltyAnalytics(
      selectedYear: asInt(json['selected_year']),
      years: (json['years'] as List? ?? const []).map((e) => asInt(e)).toList(),
      monthLabels: (json['month_labels'] as List? ?? const []).map((e) => e.toString()).toList(),
      streamData: (json['stream_data'] as List? ?? const []).map((e) => asInt(e)).toList(),
      earningsData: (json['earnings_data'] as List? ?? const []).map((e) => asDouble(e)).toList(),
    );
  }

  double get totalEarnings => earningsData.fold(0, (sum, v) => sum + v);
  int get totalStreams => streamData.fold(0, (sum, v) => sum + v);
}
