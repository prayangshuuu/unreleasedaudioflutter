class PlanModel {
  final int id;
  final String name;
  final String slug;
  final double? monthlyPrice;
  final double? yearlyPrice;
  final List<String> features;
  final int maxArtists;
  final int maxReleases;
  final int maxUsers;
  final int maxLabels;
  final String? assignRoleOnPurchase;
  final bool distributionEnabled;
  final bool analyticsEnabled;
  final bool isActive;
  final DateTime? createdAt;

  PlanModel({
    required this.id,
    required this.name,
    required this.slug,
    this.monthlyPrice,
    this.yearlyPrice,
    this.features = const [],
    this.maxArtists = 0,
    this.maxReleases = 0,
    this.maxUsers = 0,
    this.maxLabels = 0,
    this.assignRoleOnPurchase,
    this.distributionEnabled = false,
    this.analyticsEnabled = false,
    this.isActive = true,
    this.createdAt,
  });

  factory PlanModel.fromJson(Map<String, dynamic> json) => PlanModel(
        id: json['id'] as int,
        name: json['name']?.toString() ?? '',
        slug: json['slug']?.toString() ?? '',
        monthlyPrice: json['monthly_price'] is num ? (json['monthly_price'] as num).toDouble() : null,
        yearlyPrice: json['yearly_price'] is num ? (json['yearly_price'] as num).toDouble() : null,
        features: (json['features'] as List<dynamic>? ?? const []).map((e) => e.toString()).toList(),
        maxArtists: json['max_artists'] as int? ?? 0,
        maxReleases: json['max_releases'] as int? ?? 0,
        maxUsers: json['max_users'] as int? ?? 0,
        maxLabels: json['max_labels'] as int? ?? 0,
        assignRoleOnPurchase: json['assign_role_on_purchase']?.toString(),
        distributionEnabled: json['distribution_enabled'] as bool? ?? false,
        analyticsEnabled: json['analytics_enabled'] as bool? ?? false,
        isActive: json['is_active'] as bool? ?? true,
        createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
      );
}
