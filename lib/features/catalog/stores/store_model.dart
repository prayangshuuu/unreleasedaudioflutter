class StoreModel {
  final String id; // public_id
  final String name;
  final bool supportsDownload;
  final bool supportsStreaming;
  final String? logoUrl;
  final String? description;
  final bool active;
  final int? goLiveDays;
  final DateTime? createdAt;

  StoreModel({
    required this.id,
    required this.name,
    this.supportsDownload = false,
    this.supportsStreaming = false,
    this.logoUrl,
    this.description,
    this.active = true,
    this.goLiveDays,
    this.createdAt,
  });

  factory StoreModel.fromJson(Map<String, dynamic> json) => StoreModel(
        id: json['id'].toString(),
        name: json['name']?.toString() ?? '',
        supportsDownload: json['supports_download'] as bool? ?? false,
        supportsStreaming: json['supports_streaming'] as bool? ?? false,
        logoUrl: json['logo_url']?.toString(),
        description: json['description']?.toString(),
        active: json['active'] as bool? ?? true,
        goLiveDays: json['go_live_days'] as int?,
        createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
      );
}
