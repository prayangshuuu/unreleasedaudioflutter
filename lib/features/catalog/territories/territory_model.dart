class CountryModel {
  final int id;
  final int continentId;
  final String name;
  final String? isoCode;
  final String slug;

  CountryModel({
    required this.id,
    required this.continentId,
    required this.name,
    this.isoCode,
    required this.slug,
  });

  factory CountryModel.fromJson(Map<String, dynamic> json) => CountryModel(
        id: json['id'] as int,
        continentId: json['continent_id'] as int,
        name: json['name']?.toString() ?? '',
        isoCode: json['iso_code']?.toString(),
        slug: json['slug']?.toString() ?? '',
      );
}

class ContinentModel {
  final int id;
  final String name;
  final String slug;
  final int? countriesCount;
  final List<CountryModel> countries;
  final DateTime? createdAt;

  ContinentModel({
    required this.id,
    required this.name,
    required this.slug,
    this.countriesCount,
    this.countries = const [],
    this.createdAt,
  });

  factory ContinentModel.fromJson(Map<String, dynamic> json) => ContinentModel(
        id: json['id'] as int,
        name: json['name']?.toString() ?? '',
        slug: json['slug']?.toString() ?? '',
        countriesCount: json['countries_count'] as int?,
        countries: (json['countries'] as List<dynamic>? ?? const [])
            .map((e) => CountryModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
      );
}
