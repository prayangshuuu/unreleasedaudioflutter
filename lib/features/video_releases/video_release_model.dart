class VideoReleaseArtistCredit {
  final String? artistId;
  final String name;
  final String? role;

  VideoReleaseArtistCredit({this.artistId, required this.name, this.role});

  factory VideoReleaseArtistCredit.fromJson(Map<String, dynamic> json) => VideoReleaseArtistCredit(
        artistId: json['artist_id']?.toString(),
        name: json['name']?.toString() ?? '',
        role: json['role']?.toString(),
      );
}

class VideoReleaseCredits {
  final String? singer;
  final String? composer;
  final String? lyricist;
  final String? musicProducer;
  final String? videoDirector;
  final String? editor;
  final String? cinematographer;
  final String? productionCompany;

  VideoReleaseCredits({
    this.singer,
    this.composer,
    this.lyricist,
    this.musicProducer,
    this.videoDirector,
    this.editor,
    this.cinematographer,
    this.productionCompany,
  });

  factory VideoReleaseCredits.fromJson(Map<String, dynamic>? json) {
    json ??= const {};
    return VideoReleaseCredits(
      singer: json['singer']?.toString(),
      composer: json['composer']?.toString(),
      lyricist: json['lyricist']?.toString(),
      musicProducer: json['music_producer']?.toString(),
      videoDirector: json['video_director']?.toString(),
      editor: json['editor']?.toString(),
      cinematographer: json['cinematographer']?.toString(),
      productionCompany: json['production_company']?.toString(),
    );
  }
}

class VideoReleaseRights {
  final String? audioRightsOwner;
  final String? videoRightsOwner;
  final bool rightsConfirmed;
  final bool contentIdEnabled;
  final String? territoryType;
  final List<int> customCountries;

  VideoReleaseRights({
    this.audioRightsOwner,
    this.videoRightsOwner,
    this.rightsConfirmed = false,
    this.contentIdEnabled = false,
    this.territoryType,
    this.customCountries = const [],
  });

  factory VideoReleaseRights.fromJson(Map<String, dynamic>? json) {
    json ??= const {};
    return VideoReleaseRights(
      audioRightsOwner: json['audio_rights_owner']?.toString(),
      videoRightsOwner: json['video_rights_owner']?.toString(),
      rightsConfirmed: json['rights_confirmed'] as bool? ?? false,
      contentIdEnabled: json['content_id_enabled'] as bool? ?? false,
      territoryType: json['territory_type']?.toString(),
      customCountries: (json['custom_countries'] as List?)?.map((e) => int.tryParse(e.toString()) ?? 0).toList() ?? const [],
    );
  }
}

class VideoReleaseDistribution {
  final bool vevo;
  final bool youtubeMusic;
  final bool appleMusic;
  final bool tidal;

  VideoReleaseDistribution({
    this.vevo = false,
    this.youtubeMusic = false,
    this.appleMusic = false,
    this.tidal = false,
  });

  factory VideoReleaseDistribution.fromJson(Map<String, dynamic>? json) {
    json ??= const {};
    return VideoReleaseDistribution(
      vevo: json['vevo'] as bool? ?? false,
      youtubeMusic: json['youtube_music'] as bool? ?? false,
      appleMusic: json['apple_music'] as bool? ?? false,
      tidal: json['tidal'] as bool? ?? false,
    );
  }
}

class VideoReleaseAdminFields {
  final String? vevoLiveUrl;
  final String? youtubeVideoUrl;
  final String? adminNotes;
  final String? rejectionReason;

  VideoReleaseAdminFields({this.vevoLiveUrl, this.youtubeVideoUrl, this.adminNotes, this.rejectionReason});

  factory VideoReleaseAdminFields.fromJson(Map<String, dynamic>? json) {
    json ??= const {};
    return VideoReleaseAdminFields(
      vevoLiveUrl: json['vevo_live_url']?.toString(),
      youtubeVideoUrl: json['youtube_video_url']?.toString(),
      adminNotes: json['admin_notes']?.toString(),
      rejectionReason: json['rejection_reason']?.toString(),
    );
  }
}

/// Everything nested under `video` in `VideoReleaseResource` — null until a
/// `VideoReleaseDetail` row exists (i.e. before the first tab save).
class VideoReleaseDetailData {
  final String? videoType;
  final String? videoUrl;
  final String? videoFormat;
  final int? videoDuration;
  final String? videoResolution;
  final String? thumbnailUrl;
  final String? subtitleUrl;
  final String? songTitle;
  final String? isrc;
  final String? upc;
  final String? recordLabel;
  final String? publisher;
  final String? pLineOwner;
  final String? cLineOwner;
  final int? releaseYear;
  final VideoReleaseCredits credits;
  final VideoReleaseRights rights;
  final VideoReleaseDistribution distribution;
  final VideoReleaseAdminFields admin;
  final int completionPercentage;

  VideoReleaseDetailData({
    this.videoType,
    this.videoUrl,
    this.videoFormat,
    this.videoDuration,
    this.videoResolution,
    this.thumbnailUrl,
    this.subtitleUrl,
    this.songTitle,
    this.isrc,
    this.upc,
    this.recordLabel,
    this.publisher,
    this.pLineOwner,
    this.cLineOwner,
    this.releaseYear,
    VideoReleaseCredits? credits,
    VideoReleaseRights? rights,
    VideoReleaseDistribution? distribution,
    VideoReleaseAdminFields? admin,
    this.completionPercentage = 0,
  })  : credits = credits ?? VideoReleaseCredits(),
        rights = rights ?? VideoReleaseRights(),
        distribution = distribution ?? VideoReleaseDistribution(),
        admin = admin ?? VideoReleaseAdminFields();

  factory VideoReleaseDetailData.fromJson(Map<String, dynamic> json) => VideoReleaseDetailData(
        videoType: json['video_type']?.toString(),
        videoUrl: json['video_url']?.toString(),
        videoFormat: json['video_format']?.toString(),
        videoDuration: json['video_duration'] as int?,
        videoResolution: json['video_resolution']?.toString(),
        thumbnailUrl: json['thumbnail_url']?.toString(),
        subtitleUrl: json['subtitle_url']?.toString(),
        songTitle: json['song_title']?.toString(),
        isrc: json['isrc']?.toString(),
        upc: json['upc']?.toString(),
        recordLabel: json['record_label']?.toString(),
        publisher: json['publisher']?.toString(),
        pLineOwner: json['p_line_owner']?.toString(),
        cLineOwner: json['c_line_owner']?.toString(),
        releaseYear: json['release_year'] as int?,
        credits: VideoReleaseCredits.fromJson(json['credits'] as Map<String, dynamic>?),
        rights: VideoReleaseRights.fromJson(json['rights'] as Map<String, dynamic>?),
        distribution: VideoReleaseDistribution.fromJson(json['distribution'] as Map<String, dynamic>?),
        admin: VideoReleaseAdminFields.fromJson(json['admin'] as Map<String, dynamic>?),
        completionPercentage: json['completion_percentage'] as int? ?? 0,
      );
}

/// Mirrors `VideoReleaseResource`.
class VideoReleaseModel {
  final String id;
  final String title;
  final String status;
  final String? releaseDate;
  final String? label;
  final String? genre;
  final List<VideoReleaseArtistCredit> artists;
  final VideoReleaseDetailData? video;
  final DateTime? createdAt;

  VideoReleaseModel({
    required this.id,
    required this.title,
    required this.status,
    this.releaseDate,
    this.label,
    this.genre,
    this.artists = const [],
    this.video,
    this.createdAt,
  });

  bool get isDraft => status == 'draft';

  factory VideoReleaseModel.fromJson(Map<String, dynamic> json) => VideoReleaseModel(
        id: json['id'].toString(),
        title: json['title']?.toString() ?? '',
        status: json['status']?.toString() ?? 'draft',
        releaseDate: json['release_date']?.toString(),
        label: json['label']?.toString(),
        genre: json['genre']?.toString(),
        artists: (json['artists'] as List?)
                ?.map((e) => VideoReleaseArtistCredit.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
        video: json['video'] is Map<String, dynamic> ? VideoReleaseDetailData.fromJson(json['video'] as Map<String, dynamic>) : null,
        createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
      );
}
