class SubGenreModel {
  final int id;
  final int genreId;
  final String name;
  final String slug;

  SubGenreModel({required this.id, required this.genreId, required this.name, required this.slug});

  factory SubGenreModel.fromJson(Map<String, dynamic> json) => SubGenreModel(
        id: json['id'] as int,
        genreId: json['genre_id'] as int,
        name: json['name']?.toString() ?? '',
        slug: json['slug']?.toString() ?? '',
      );
}

class GenreModel {
  final int id;
  final String name;
  final String slug;
  final int? subGenresCount;
  final int? releasesCount;
  final List<SubGenreModel> subGenres;
  final DateTime? createdAt;

  GenreModel({
    required this.id,
    required this.name,
    required this.slug,
    this.subGenresCount,
    this.releasesCount,
    this.subGenres = const [],
    this.createdAt,
  });

  factory GenreModel.fromJson(Map<String, dynamic> json) => GenreModel(
        id: json['id'] as int,
        name: json['name']?.toString() ?? '',
        slug: json['slug']?.toString() ?? '',
        subGenresCount: json['sub_genres_count'] as int?,
        releasesCount: json['releases_count'] as int?,
        subGenres: (json['sub_genres'] as List<dynamic>? ?? const [])
            .map((e) => SubGenreModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
      );
}
