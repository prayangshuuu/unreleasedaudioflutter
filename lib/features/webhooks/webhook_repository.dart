import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_providers.dart';
import '../../models/paginated.dart';
import 'webhook_models.dart';

/// Wraps `/webhooks` (outbound webhook subscriptions). Scoped server-side to
/// the creating user unless the caller is platform staff — no extra client
/// scoping needed, the API already filters the list for us.
class WebhookRepository {
  final ApiClient _client;

  WebhookRepository(this._client);

  Future<Paginated<Webhook>> list({int page = 1}) async {
    final data = await _client.get('/webhooks', query: {'page': page});
    return Paginated.fromJson(data as Map<String, dynamic>, Webhook.fromJson);
  }

  Future<Webhook> show(int id) async {
    final data = await _client.get('/webhooks/$id');
    return Webhook.fromJson(data as Map<String, dynamic>);
  }

  /// Returns the created webhook, including its plaintext `secret` — shown
  /// only this once.
  Future<Webhook> create({required String url, required List<String> events, bool isActive = true}) async {
    final data = await _client.post('/webhooks', data: {
      'url': url,
      'events': events,
      'is_active': isActive,
    });
    return Webhook.fromJson(data as Map<String, dynamic>);
  }

  Future<Webhook> update(int id, {String? url, List<String>? events, bool? isActive}) async {
    final data = await _client.patch('/webhooks/$id', data: {
      if (url != null) 'url': url,
      if (events != null) 'events': events,
      if (isActive != null) 'is_active': isActive,
    });
    return Webhook.fromJson(data as Map<String, dynamic>);
  }

  Future<void> delete(int id) => _client.delete('/webhooks/$id');

  /// Rotates the signing secret. Returns the new plaintext secret — shown
  /// only this once.
  Future<Webhook> regenerateSecret(int id) async {
    final data = await _client.post('/webhooks/$id/regenerate-secret');
    return Webhook.fromJson(data as Map<String, dynamic>);
  }

  Future<Paginated<WebhookLog>> logs(int id, {int page = 1}) async {
    final data = await _client.get('/webhooks/$id/logs', query: {'page': page});
    return Paginated.fromJson(data as Map<String, dynamic>, WebhookLog.fromJson);
  }
}

final webhookRepositoryProvider = Provider<WebhookRepository>((ref) {
  return WebhookRepository(ref.watch(apiClientProvider));
});

final webhookDetailProvider = FutureProvider.autoDispose.family<Webhook, int>((ref, id) {
  return ref.watch(webhookRepositoryProvider).show(id);
});
