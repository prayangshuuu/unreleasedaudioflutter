class LabelOwner {
  final int id;
  final String name;

  LabelOwner({required this.id, required this.name});

  factory LabelOwner.fromJson(Map<String, dynamic> json) =>
      LabelOwner(id: json['id'] as int, name: json['name']?.toString() ?? '');
}

/// Mirrors `LabelResource`.
class LabelModel {
  final String id;
  final String name;
  final String? slug;
  final String? imageUrl;
  final LabelOwner? owner;
  final int? artistsCount;
  final bool featuredOnLanding;
  final DateTime? createdAt;

  LabelModel({
    required this.id,
    required this.name,
    this.slug,
    this.imageUrl,
    this.owner,
    this.artistsCount,
    this.featuredOnLanding = false,
    this.createdAt,
  });

  factory LabelModel.fromJson(Map<String, dynamic> json) => LabelModel(
        id: json['id'].toString(),
        name: json['name']?.toString() ?? '',
        slug: json['slug']?.toString(),
        imageUrl: json['image_url']?.toString(),
        owner: json['owner'] is Map<String, dynamic> ? LabelOwner.fromJson(json['owner'] as Map<String, dynamic>) : null,
        artistsCount: json['artists_count'] as int?,
        featuredOnLanding: json['featured_on_landing'] as bool? ?? false,
        createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
      );
}
