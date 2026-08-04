class LabelMembership {
  final String labelId;
  final String name;
  final String? role;
  final String? status;

  LabelMembership({required this.labelId, required this.name, this.role, this.status});

  factory LabelMembership.fromJson(Map<String, dynamic> json) => LabelMembership(
        labelId: json['id'].toString(),
        name: json['name']?.toString() ?? '',
        role: json['role']?.toString(),
        status: json['status']?.toString(),
      );
}

class AppUser {
  final int id;
  final String name;
  final String email;
  final String? clientNumber;
  final bool emailVerified;
  final String? profilePhotoUrl;
  final List<String> roles;
  final List<LabelMembership> labels;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.clientNumber,
    this.emailVerified = false,
    this.profilePhotoUrl,
    this.roles = const [],
    this.labels = const [],
  });

  bool get isAdmin => roles.contains('admin');
  bool get isCustomer => roles.contains('user');

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'] as int,
        name: json['name']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
        clientNumber: json['client_number']?.toString(),
        emailVerified: json['email_verified'] as bool? ?? false,
        profilePhotoUrl: json['profile_photo_url']?.toString(),
        roles: (json['roles'] as List?)?.map((e) => e.toString()).toList() ?? const [],
        labels: (json['labels'] as List?)
                ?.map((e) => LabelMembership.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
      );
}
