import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_providers.dart';
import '../../models/paginated.dart';
import 'notification_models.dart';

class NotificationRepository {
  final ApiClient _client;

  NotificationRepository(this._client);

  Future<Paginated<AppNotification>> list({int page = 1}) async {
    final data = await _client.get('/notifications', query: {'page': page});
    return Paginated.fromJson(data as Map<String, dynamic>, AppNotification.fromJson);
  }

  Future<void> markAsRead(String id) => _client.post('/notifications/$id/read');

  Future<void> markAllAsRead() => _client.post('/notifications/read-all');
}

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepository(ref.watch(apiClientProvider));
});
