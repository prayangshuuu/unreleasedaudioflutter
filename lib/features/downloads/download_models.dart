class UserDownload {
  final int id;
  final String title;
  final String type;
  final String status;
  final DateTime? expiresAt;
  final bool expired;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  UserDownload({
    required this.id,
    required this.title,
    required this.type,
    required this.status,
    this.expiresAt,
    this.expired = false,
    this.createdAt,
    this.updatedAt,
  });

  bool get isReady => status == 'completed' && !expired;

  factory UserDownload.fromJson(Map<String, dynamic> json) => UserDownload(
        id: json['id'] as int,
        title: json['title']?.toString() ?? 'Download',
        type: json['type']?.toString() ?? '',
        status: json['status']?.toString() ?? '',
        expiresAt: json['expires_at'] != null ? DateTime.tryParse(json['expires_at'].toString()) : null,
        expired: json['expired'] as bool? ?? false,
        createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
        updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at'].toString()) : null,
      );
}
