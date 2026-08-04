class ServiceModel {
  final int id;
  final String title;
  final String description;
  final String? iconUrl;
  final bool isActive;
  final DateTime? createdAt;

  ServiceModel({
    required this.id,
    required this.title,
    required this.description,
    this.iconUrl,
    this.isActive = true,
    this.createdAt,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) => ServiceModel(
        id: json['id'] as int,
        title: json['title']?.toString() ?? '',
        description: json['description']?.toString() ?? '',
        iconUrl: json['icon_url']?.toString(),
        isActive: json['is_active'] as bool? ?? true,
        createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
      );
}
