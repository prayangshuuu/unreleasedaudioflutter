class AuditLogActor {
  final int id;
  final String name;
  final String email;

  AuditLogActor({required this.id, required this.name, required this.email});

  factory AuditLogActor.fromJson(Map<String, dynamic> json) => AuditLogActor(
        id: json['id'] as int,
        name: json['name']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
      );
}

class AuditLogLabelRef {
  final String id;
  final String name;

  AuditLogLabelRef({required this.id, required this.name});

  factory AuditLogLabelRef.fromJson(Map<String, dynamic> json) => AuditLogLabelRef(
        id: json['id'].toString(),
        name: json['name']?.toString() ?? '',
      );
}

class AuditLog {
  final int id;
  final String action;
  final Map<String, dynamic>? metadata;
  final AuditLogActor? actor;
  final AuditLogLabelRef? label;
  final DateTime? createdAt;

  AuditLog({
    required this.id,
    required this.action,
    this.metadata,
    this.actor,
    this.label,
    this.createdAt,
  });

  factory AuditLog.fromJson(Map<String, dynamic> json) => AuditLog(
        id: json['id'] as int,
        action: json['action']?.toString() ?? '',
        metadata: (json['metadata'] as Map?)?.cast<String, dynamic>(),
        actor: json['actor'] != null ? AuditLogActor.fromJson(json['actor'] as Map<String, dynamic>) : null,
        label: json['label'] != null ? AuditLogLabelRef.fromJson(json['label'] as Map<String, dynamic>) : null,
        createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
      );
}
