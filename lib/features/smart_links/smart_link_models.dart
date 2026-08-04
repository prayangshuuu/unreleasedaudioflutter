class SmartLinkReleaseRef {
  final String id;
  final String title;

  SmartLinkReleaseRef({required this.id, required this.title});

  factory SmartLinkReleaseRef.fromJson(Map<String, dynamic> json) => SmartLinkReleaseRef(
        id: json['id']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
      );
}

class SmartLinkArtistRef {
  final String id;
  final String? name;

  SmartLinkArtistRef({required this.id, this.name});

  factory SmartLinkArtistRef.fromJson(Map<String, dynamic> json) => SmartLinkArtistRef(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString(),
      );
}

class SmartLinkPlatformLink {
  final int id;
  final int smartLinkId;
  final String platformName;
  final String url;
  final int order;
  final int? visitsCount;

  SmartLinkPlatformLink({
    required this.id,
    required this.smartLinkId,
    required this.platformName,
    required this.url,
    required this.order,
    this.visitsCount,
  });

  factory SmartLinkPlatformLink.fromJson(Map<String, dynamic> json) => SmartLinkPlatformLink(
        id: json['id'] as int,
        smartLinkId: json['smart_link_id'] as int,
        platformName: json['platform_name']?.toString() ?? '',
        url: json['url']?.toString() ?? '',
        order: json['order'] as int? ?? 0,
        visitsCount: json['visits_count'] as int?,
      );
}

class SmartLinkAnalytics {
  final int totalViews;
  final int totalClicks;
  final Map<String, int> clicksPerPlatform;

  SmartLinkAnalytics({
    required this.totalViews,
    required this.totalClicks,
    required this.clicksPerPlatform,
  });

  factory SmartLinkAnalytics.fromJson(Map<String, dynamic> json) => SmartLinkAnalytics(
        totalViews: json['total_views'] as int? ?? 0,
        totalClicks: json['total_clicks'] as int? ?? 0,
        clicksPerPlatform: (json['clicks_per_platform'] as Map?)?.map(
              (key, value) => MapEntry(key.toString(), (value as num?)?.toInt() ?? 0),
            ) ??
            const {},
      );
}

class SmartLink {
  final int id;
  final int releaseId;
  final int? artistId;
  final String title;
  final String slug;
  final String url;
  final String status;
  final DateTime? releaseDate;
  final SmartLinkReleaseRef? release;
  final SmartLinkArtistRef? artist;
  final List<SmartLinkPlatformLink> platforms;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final SmartLinkAnalytics? analytics;

  SmartLink({
    required this.id,
    required this.releaseId,
    this.artistId,
    required this.title,
    required this.slug,
    required this.url,
    required this.status,
    this.releaseDate,
    this.release,
    this.artist,
    this.platforms = const [],
    this.createdAt,
    this.updatedAt,
    this.analytics,
  });

  factory SmartLink.fromJson(Map<String, dynamic> json) => SmartLink(
        id: json['id'] as int,
        releaseId: json['release_id'] as int,
        artistId: json['artist_id'] as int?,
        title: json['title']?.toString() ?? '',
        slug: json['slug']?.toString() ?? '',
        url: json['url']?.toString() ?? '',
        status: json['status']?.toString() ?? 'inactive',
        releaseDate: json['release_date'] != null ? DateTime.tryParse(json['release_date'].toString()) : null,
        release: json['release'] != null ? SmartLinkReleaseRef.fromJson(json['release'] as Map<String, dynamic>) : null,
        artist: json['artist'] != null ? SmartLinkArtistRef.fromJson(json['artist'] as Map<String, dynamic>) : null,
        platforms: (json['platforms'] as List?)
                ?.map((e) => SmartLinkPlatformLink.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
        createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
        updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at'].toString()) : null,
        analytics: json['analytics'] != null ? SmartLinkAnalytics.fromJson(json['analytics'] as Map<String, dynamic>) : null,
      );
}

/// A single platform-link row on the create/edit form (name + target URL).
class SmartLinkPlatformInput {
  String name;
  String url;

  SmartLinkPlatformInput({this.name = '', this.url = ''});

  Map<String, dynamic> toJson() => {'name': name, 'url': url};
}
