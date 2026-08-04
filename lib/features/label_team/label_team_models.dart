/// Decodes the `permissions` JSON column, which is stored as either a flat
/// list of permission-name strings (as written by `UserApiController` when
/// attaching a platform "user"-role account to their own label) or a
/// `{permission: bool}` map (as validated/written by every `LabelUser`
/// endpoint this feature actually drives). Handling both keeps this screen
/// safe regardless of how a given row was created.
Map<String, bool> decodePermissions(dynamic raw) {
  if (raw is Map) {
    return raw.map((key, value) => MapEntry(key.toString(), value == true || value == 1 || value == '1'));
  }
  if (raw is List) {
    return {for (final e in raw) e.toString(): true};
  }
  return const {};
}

/// The four permission keys used consistently across the backend (see
/// `UserApiController::store/update` and `RoleSeeder`). The API doesn't
/// expose a canonical permission catalogue endpoint, so this list is
/// hardcoded here as the best available source of truth.
const kLabelPermissionKeys = [
  'view_releases',
  'edit_releases',
  'view_financials',
  'manage_users',
];

const kLabelRoles = ['admin', 'member', 'viewer'];
const kLabelMemberStatuses = ['active', 'suspended'];

class LabelMember {
  final int userId;
  final String userName;
  final String userEmail;
  final int? labelUserId;
  final String? role;
  final String? accessScope;
  final List<int> allowedArtistIds;
  final Map<String, bool> permissions;
  final String? status;
  final Map<String, dynamic>? activeOverride;
  final DateTime? joinedAt;

  LabelMember({
    required this.userId,
    required this.userName,
    required this.userEmail,
    this.labelUserId,
    this.role,
    this.accessScope,
    this.allowedArtistIds = const [],
    this.permissions = const {},
    this.status,
    this.activeOverride,
    this.joinedAt,
  });

  factory LabelMember.fromJson(Map<String, dynamic> json) {
    final user = (json['user'] as Map?)?.cast<String, dynamic>() ?? const {};
    return LabelMember(
      userId: user['id'] as int? ?? 0,
      userName: user['name']?.toString() ?? '',
      userEmail: user['email']?.toString() ?? '',
      labelUserId: json['label_user_id'] as int?,
      role: json['role']?.toString(),
      accessScope: json['access_scope']?.toString(),
      allowedArtistIds: (json['allowed_artist_ids'] as List?)?.map((e) => e as int).toList() ?? const [],
      permissions: decodePermissions(json['permissions']),
      status: json['status']?.toString(),
      activeOverride: (json['active_override'] as Map?)?.cast<String, dynamic>(),
      joinedAt: json['joined_at'] != null ? DateTime.tryParse(json['joined_at'].toString()) : null,
    );
  }
}

class PermissionTemplate {
  final int id;
  final String name;
  final Map<String, bool> permissions;

  PermissionTemplate({required this.id, required this.name, required this.permissions});

  factory PermissionTemplate.fromJson(Map<String, dynamic> json) => PermissionTemplate(
        id: json['id'] as int,
        name: json['name']?.toString() ?? '',
        permissions: decodePermissions(json['permissions']),
      );
}

class LabelRef {
  final String id;
  final String name;

  LabelRef({required this.id, required this.name});

  factory LabelRef.fromJson(Map<String, dynamic> json) => LabelRef(
        id: json['id'].toString(),
        name: json['name']?.toString() ?? '',
      );
}

class LabelInvitation {
  final int id;
  final LabelRef? label;
  final String email;
  final String role;
  final String? accessScope;
  final List<int> allowedArtistIds;
  final Map<String, bool> permissions;
  final int? templateId;
  final String status;
  final bool expired;
  final DateTime? expiresAt;
  final DateTime? acceptedAt;
  final DateTime? createdAt;

  LabelInvitation({
    required this.id,
    this.label,
    required this.email,
    required this.role,
    this.accessScope,
    this.allowedArtistIds = const [],
    this.permissions = const {},
    this.templateId,
    required this.status,
    this.expired = false,
    this.expiresAt,
    this.acceptedAt,
    this.createdAt,
  });

  factory LabelInvitation.fromJson(Map<String, dynamic> json) => LabelInvitation(
        id: json['id'] as int,
        label: json['label'] != null ? LabelRef.fromJson(json['label'] as Map<String, dynamic>) : null,
        email: json['email']?.toString() ?? '',
        role: json['role']?.toString() ?? '',
        accessScope: json['access_scope']?.toString(),
        allowedArtistIds: (json['allowed_artist_ids'] as List?)?.map((e) => e as int).toList() ?? const [],
        permissions: decodePermissions(json['permissions']),
        templateId: json['template_id'] as int?,
        status: json['status']?.toString() ?? 'pending',
        expired: json['expired'] as bool? ?? false,
        expiresAt: json['expires_at'] != null ? DateTime.tryParse(json['expires_at'].toString()) : null,
        acceptedAt: json['accepted_at'] != null ? DateTime.tryParse(json['accepted_at'].toString()) : null,
        createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
      );
}
