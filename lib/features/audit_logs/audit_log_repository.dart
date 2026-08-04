import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_providers.dart';
import '../../models/paginated.dart';
import 'audit_log_models.dart';

/// Wraps the read-only `/audit-logs` admin endpoints. The backend supports
/// filtering by `user_id` (actor), `action`, and a `date_from`/`date_to`
/// range (see `AuditLogApiController::index`).
class AuditLogRepository {
  final ApiClient _client;

  AuditLogRepository(this._client);

  Future<Paginated<AuditLog>> list({
    int page = 1,
    int? userId,
    String? action,
    String? dateFrom,
    String? dateTo,
  }) async {
    final data = await _client.get('/audit-logs', query: {
      'page': page,
      if (userId != null) 'user_id': userId,
      if (action != null && action.trim().isNotEmpty) 'action': action.trim(),
      if (dateFrom != null && dateFrom.isNotEmpty) 'date_from': dateFrom,
      if (dateTo != null && dateTo.isNotEmpty) 'date_to': dateTo,
    });
    return Paginated.fromJson(data as Map<String, dynamic>, AuditLog.fromJson);
  }

  Future<AuditLog> show(int id) async {
    final data = await _client.get('/audit-logs/$id');
    return AuditLog.fromJson(data as Map<String, dynamic>);
  }
}

final auditLogRepositoryProvider = Provider<AuditLogRepository>((ref) {
  return AuditLogRepository(ref.watch(apiClientProvider));
});

final auditLogDetailProvider = FutureProvider.autoDispose.family<AuditLog, int>((ref, id) {
  return ref.watch(auditLogRepositoryProvider).show(id);
});
