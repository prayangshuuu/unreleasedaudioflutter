class AppNotification {
  final String id;
  final String type;
  final Map<String, dynamic> data;
  final DateTime? readAt;
  final DateTime createdAt;

  AppNotification({
    required this.id,
    required this.type,
    required this.data,
    required this.readAt,
    required this.createdAt,
  });

  bool get isUnread => readAt == null;

  String get title => data['title']?.toString() ?? data['message']?.toString() ?? _fallbackTitle;
  String? get body => data['body']?.toString() ?? data['description']?.toString();

  String get _fallbackTitle {
    final parts = type.split('\\');
    return parts.isNotEmpty ? parts.last.replaceAll('Notification', '') : 'Notification';
  }

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
        id: json['id'].toString(),
        type: json['type']?.toString() ?? '',
        data: (json['data'] as Map?)?.cast<String, dynamic>() ?? const {},
        readAt: json['read_at'] != null ? DateTime.tryParse(json['read_at'].toString()) : null,
        createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      );
}
