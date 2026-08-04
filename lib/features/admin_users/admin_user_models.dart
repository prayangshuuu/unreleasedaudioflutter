/// Local model for platform user administration (`/users` admin endpoints).
///
/// Deliberately separate from `lib/models/user.dart`'s `AppUser` (the
/// currently-authenticated user model used by the auth layer) so this
/// feature never has to touch a file outside `lib/features/admin_users/`.
class AdminUserLabel {
  final String id;
  final String name;
  final String? role;
  final String? status;

  AdminUserLabel({required this.id, required this.name, this.role, this.status});

  factory AdminUserLabel.fromJson(Map<String, dynamic> json) => AdminUserLabel(
        id: json['id'].toString(),
        name: json['name']?.toString() ?? '',
        role: json['role']?.toString(),
        status: json['status']?.toString(),
      );
}

class AdminUser {
  final int id;
  final String name;
  final String email;
  final String? clientNumber;
  final bool emailVerified;
  final String? profilePhotoUrl;
  final List<String> roles;
  final List<AdminUserLabel> labels;
  final DateTime? createdAt;

  AdminUser({
    required this.id,
    required this.name,
    required this.email,
    this.clientNumber,
    this.emailVerified = false,
    this.profilePhotoUrl,
    this.roles = const [],
    this.labels = const [],
    this.createdAt,
  });

  bool get isAdmin => roles.contains('admin');
  String get primaryRole => roles.isNotEmpty ? roles.first : 'user';

  factory AdminUser.fromJson(Map<String, dynamic> json) => AdminUser(
        id: json['id'] as int,
        name: json['name']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
        clientNumber: json['client_number']?.toString(),
        emailVerified: json['email_verified'] as bool? ?? false,
        profilePhotoUrl: json['profile_photo_url']?.toString(),
        roles: (json['roles'] as List?)?.map((e) => e.toString()).toList() ?? const [],
        labels: (json['labels'] as List?)
                ?.map((e) => AdminUserLabel.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
        createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
      );
}
