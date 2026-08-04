/// Small parsing helpers shared by every financial model — Laravel commonly
/// serializes decimal columns as numeric strings, so every money/int field
/// needs to tolerate both `num` and `String` JSON representations.
double? asDoubleOrNull(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

double asDouble(dynamic value, {double fallback = 0}) => asDoubleOrNull(value) ?? fallback;

int? asIntOrNull(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}

int asInt(dynamic value, {int fallback = 0}) => asIntOrNull(value) ?? fallback;

/// Parses the small `{id, name}`-shaped nested objects used throughout the
/// financial resources (user, plan, label, release, track summaries).
class RefSummary {
  final String id;
  final String name;

  RefSummary({required this.id, required this.name});

  static RefSummary? fromJsonOrNull(dynamic json) {
    if (json == null || json is! Map) return null;
    return RefSummary(
      id: json['id']?.toString() ?? '',
      name: (json['name'] ?? json['title'])?.toString() ?? '',
    );
  }
}
