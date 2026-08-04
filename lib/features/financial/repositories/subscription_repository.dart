import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_providers.dart';
import '../../../models/paginated.dart';
import '../models/plan_summary.dart';
import '../models/subscription.dart';

/// Form data for assigning/updating a user's subscription
/// (`GET /admin/subscriptions/{userId}/create`).
class SubscriptionAssignmentForm {
  final List<PlanSummary> plans;
  final Subscription? currentSubscription;
  final bool subscriptionsEnabled;

  SubscriptionAssignmentForm({
    required this.plans,
    this.currentSubscription,
    required this.subscriptionsEnabled,
  });

  factory SubscriptionAssignmentForm.fromJson(Map<String, dynamic> json) {
    final currentJson = json['current_subscription'];
    return SubscriptionAssignmentForm(
      plans: (json['plans'] as List? ?? const [])
          .map((e) => PlanSummary.fromJson((e as Map).cast<String, dynamic>()))
          .toList(),
      currentSubscription:
          (currentJson is Map) ? Subscription.fromJson(currentJson.cast<String, dynamic>()) : null,
      subscriptionsEnabled: json['subscriptions_enabled'] as bool? ?? false,
    );
  }
}

/// Wraps every `/admin/subscriptions/*` endpoint.
class SubscriptionRepository {
  final ApiClient _client;

  SubscriptionRepository(this._client);

  /// `index` returns a plain (non-paginated) JSON array of every subscription.
  Future<List<Subscription>> list() async {
    final data = await _client.get('/admin/subscriptions');
    return (data as List? ?? const [])
        .map((e) => Subscription.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
  }

  /// NOTE: this endpoint returns a *raw* Laravel paginator (flat
  /// `current_page`/`last_page`/`total` keys), not the `{data, meta}`
  /// Resource-wrapped shape every other paginated endpoint uses — so it
  /// can't go through `Paginated.fromJson`.
  Future<Paginated<AssignableUser>> assignableUsers({int page = 1}) async {
    final data = await _client.get('/admin/subscriptions/assign', query: {'page': page}) as Map<String, dynamic>;
    final items = (data['data'] as List? ?? const [])
        .map((e) => AssignableUser.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
    return Paginated<AssignableUser>(
      items: items,
      currentPage: data['current_page'] as int? ?? 1,
      lastPage: data['last_page'] as int? ?? 1,
      total: data['total'] as int? ?? items.length,
    );
  }

  Future<SubscriptionAssignmentForm> assignmentForm(int userId) async {
    final data = await _client.get('/admin/subscriptions/$userId/create');
    return SubscriptionAssignmentForm.fromJson(data as Map<String, dynamic>);
  }

  Future<Subscription> assign({
    required int userId,
    required int planId,
    required String status,
    String? startsAt,
    String? endsAt,
    String? trialEndsAt,
  }) async {
    final data = await _client.post('/admin/subscriptions/$userId', data: {
      'plan_id': planId,
      'status': status,
      if (startsAt != null) 'starts_at': startsAt,
      if (endsAt != null) 'ends_at': endsAt,
      if (trialEndsAt != null) 'trial_ends_at': trialEndsAt,
    });
    return Subscription.fromJson(data as Map<String, dynamic>);
  }

  Future<Subscription> pause(int subscriptionId) async {
    final data = await _client.post('/admin/subscriptions/$subscriptionId/pause');
    return Subscription.fromJson(data as Map<String, dynamic>);
  }

  Future<Subscription> resume(int subscriptionId) async {
    final data = await _client.post('/admin/subscriptions/$subscriptionId/resume');
    return Subscription.fromJson(data as Map<String, dynamic>);
  }

  Future<Subscription> cancel(int subscriptionId) async {
    final data = await _client.post('/admin/subscriptions/$subscriptionId/cancel');
    return Subscription.fromJson(data as Map<String, dynamic>);
  }

  Future<Subscription> downgrade(int subscriptionId) async {
    final data = await _client.post('/admin/subscriptions/$subscriptionId/downgrade');
    return Subscription.fromJson(data as Map<String, dynamic>);
  }

  Future<void> delete(int subscriptionId) => _client.delete('/admin/subscriptions/$subscriptionId');
}

final subscriptionRepositoryProvider = Provider<SubscriptionRepository>((ref) {
  return SubscriptionRepository(ref.watch(apiClientProvider));
});

final subscriptionListProvider = FutureProvider.autoDispose<List<Subscription>>((ref) {
  return ref.watch(subscriptionRepositoryProvider).list();
});
