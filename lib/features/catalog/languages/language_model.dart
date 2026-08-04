class LanguageModel {
  final int id;
  final String name;
  final String slug;
  final int? releasesCount;
  final DateTime? createdAt;

  LanguageModel({
    required this.id,
    required this.name,
    required this.slug,
    this.releasesCount,
    this.createdAt,
  });

  factory LanguageModel.fromJson(Map<String, dynamic> json) => LanguageModel(
        id: json['id'] as int,
        name: json['name']?.toString() ?? '',
        slug: json['slug']?.toString() ?? '',
        releasesCount: json['releases_count'] as int?,
        createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
      );
}
