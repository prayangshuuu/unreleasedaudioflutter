/// Social links derived server-side from the artist's stored platform IDs.
class ArtistSocialLinks {
  final String? spotify;
  final String? appleMusic;
  final String? x;

  ArtistSocialLinks({this.spotify, this.appleMusic, this.x});

  factory ArtistSocialLinks.fromJson(Map<String, dynamic>? json) {
    if (json == null) return ArtistSocialLinks();
    return ArtistSocialLinks(
      spotify: json['spotify']?.toString(),
      appleMusic: json['apple_music']?.toString(),
      x: json['x']?.toString(),
    );
  }

  bool get isEmpty => spotify == null && appleMusic == null && x == null;
}

/// Mirrors `ArtistResource` — note the resource is intentionally minimal
/// (no country/other social IDs are echoed back), so the model only carries
/// what the API actually returns.
class ArtistModel {
  final String id;
  final String name;
  final String? stageName;
  final String? artistType;
  final String? bio;
  final ArtistSocialLinks socialLinks;
  final DateTime? createdAt;

  ArtistModel({
    required this.id,
    required this.name,
    this.stageName,
    this.artistType,
    this.bio,
    ArtistSocialLinks? socialLinks,
    this.createdAt,
  }) : socialLinks = socialLinks ?? ArtistSocialLinks();

  String get displayName => (stageName != null && stageName!.isNotEmpty) ? stageName! : name;

  factory ArtistModel.fromJson(Map<String, dynamic> json) => ArtistModel(
        id: json['id'].toString(),
        name: json['name']?.toString() ?? '',
        stageName: json['stage_name']?.toString(),
        artistType: json['artist_type']?.toString(),
        bio: json['bio']?.toString(),
        socialLinks: ArtistSocialLinks.fromJson(json['social_links'] as Map<String, dynamic>?),
        createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
      );
}
