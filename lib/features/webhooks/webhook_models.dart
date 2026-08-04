class WebhookCreator {
  final int id;
  final String name;
  final String email;

  WebhookCreator({required this.id, required this.name, required this.email});

  factory WebhookCreator.fromJson(Map<String, dynamic> json) => WebhookCreator(
        id: json['id'] as int,
        name: json['name']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
      );
}

class Webhook {
  final int id;
  final String url;
  final List<String> events;
  final bool isActive;
  /// Only populated right after create/regenerate-secret — never on index/show.
  final String? secret;
  final WebhookCreator? creator;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Webhook({
    required this.id,
    required this.url,
    required this.events,
    required this.isActive,
    this.secret,
    this.creator,
    this.createdAt,
    this.updatedAt,
  });

  factory Webhook.fromJson(Map<String, dynamic> json) => Webhook(
        id: json['id'] as int,
        url: json['url']?.toString() ?? '',
        events: (json['events'] as List?)?.map((e) => e.toString()).toList() ?? const [],
        isActive: json['is_active'] as bool? ?? false,
        secret: json['secret']?.toString(),
        creator: json['creator'] != null ? WebhookCreator.fromJson(json['creator'] as Map<String, dynamic>) : null,
        createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
        updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at'].toString()) : null,
      );
}

class WebhookLog {
  final int id;
  final int webhookId;
  final String event;
  final dynamic payload;
  final int? responseCode;
  final String? responseBody;
  final bool successful;
  final DateTime? createdAt;

  WebhookLog({
    required this.id,
    required this.webhookId,
    required this.event,
    this.payload,
    this.responseCode,
    this.responseBody,
    required this.successful,
    this.createdAt,
  });

  factory WebhookLog.fromJson(Map<String, dynamic> json) => WebhookLog(
        id: json['id'] as int,
        webhookId: json['webhook_id'] as int,
        event: json['event']?.toString() ?? '',
        payload: json['payload'],
        responseCode: json['response_code'] as int?,
        responseBody: json['response_body']?.toString(),
        successful: json['successful'] as bool? ?? false,
        createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
      );
}
