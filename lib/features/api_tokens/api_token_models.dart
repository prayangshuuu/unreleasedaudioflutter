class ApiToken {
  final int id;
  final String name;
  final List<String> abilities;
  final DateTime? lastUsedAt;
  final DateTime? expiresAt;
  final DateTime? createdAt;

  ApiToken({
    required this.id,
    required this.name,
    this.abilities = const [],
    this.lastUsedAt,
    this.expiresAt,
    this.createdAt,
  });

  factory ApiToken.fromJson(Map<String, dynamic> json) => ApiToken(
        id: json['id'] as int,
        name: json['name']?.toString() ?? '',
        abilities: (json['abilities'] as List?)?.map((e) => e.toString()).toList() ?? const [],
        lastUsedAt: json['last_used_at'] != null ? DateTime.tryParse(json['last_used_at'].toString()) : null,
        expiresAt: json['expires_at'] != null ? DateTime.tryParse(json['expires_at'].toString()) : null,
        createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
      );
}
