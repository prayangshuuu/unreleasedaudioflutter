class CreditRoleModel {
  final int id;
  final int creditCategoryId;
  final String name;
  final String slug;

  CreditRoleModel({required this.id, required this.creditCategoryId, required this.name, required this.slug});

  factory CreditRoleModel.fromJson(Map<String, dynamic> json) => CreditRoleModel(
        id: json['id'] as int,
        creditCategoryId: json['credit_category_id'] as int,
        name: json['name']?.toString() ?? '',
        slug: json['slug']?.toString() ?? '',
      );
}

class CreditCategoryModel {
  final int id;
  final String name;
  final String slug;
  final int? rolesCount;
  final int? creditsCount;
  final List<CreditRoleModel> roles;
  final DateTime? createdAt;

  CreditCategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    this.rolesCount,
    this.creditsCount,
    this.roles = const [],
    this.createdAt,
  });

  factory CreditCategoryModel.fromJson(Map<String, dynamic> json) => CreditCategoryModel(
        id: json['id'] as int,
        name: json['name']?.toString() ?? '',
        slug: json['slug']?.toString() ?? '',
        rolesCount: json['roles_count'] as int?,
        creditsCount: json['credits_count'] as int?,
        roles: (json['roles'] as List<dynamic>? ?? const [])
            .map((e) => CreditRoleModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
      );
}
