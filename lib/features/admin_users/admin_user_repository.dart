import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_providers.dart';
import '../../models/paginated.dart';
import 'admin_user_models.dart';

/// Wraps the admin-only `/users` endpoints (see REST_API.md "Users (admin)").
class AdminUserRepository {
  final ApiClient _client;

  AdminUserRepository(this._client);

  Future<Paginated<AdminUser>> list({int page = 1}) async {
    final data = await _client.get('/users', query: {'page': page});
    return Paginated.fromJson(data as Map<String, dynamic>, AdminUser.fromJson);
  }

  Future<AdminUser> show(int id) async {
    final data = await _client.get('/users/$id');
    return AdminUser.fromJson(data as Map<String, dynamic>);
  }

  /// [role] is one of the platform roles ('admin' or 'user'), or null for none.
  /// [newLabelName], when [role] is 'user', creates and attaches a fresh label
  /// for that user (mirrors `StoreUserRequest`'s `new_label_name` field — the
  /// backend requires a label to exist for `user`-role accounts).
  Future<AdminUser> create({
    required String name,
    required String email,
    required String password,
    String? role,
    bool emailVerified = false,
    String? newLabelName,
  }) async {
    final data = await _client.post('/users', data: {
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': password,
      if (role != null) 'role': role,
      'email_verified': emailVerified,
      if (newLabelName != null && newLabelName.trim().isNotEmpty) 'new_label_name': newLabelName.trim(),
    });
    return AdminUser.fromJson(data as Map<String, dynamic>);
  }

  Future<AdminUser> update(
    int id, {
    required String name,
    required String email,
    String? password,
    String? role,
    bool emailVerified = false,
  }) async {
    final data = await _client.patch('/users/$id', data: {
      'name': name,
      'email': email,
      if (password != null && password.isNotEmpty) ...{
        'password': password,
        'password_confirmation': password,
      },
      if (role != null) 'role': role,
      'email_verified': emailVerified,
    });
    return AdminUser.fromJson(data as Map<String, dynamic>);
  }

  Future<void> delete(int id) => _client.delete('/users/$id');
}

final adminUserRepositoryProvider = Provider<AdminUserRepository>((ref) {
  return AdminUserRepository(ref.watch(apiClientProvider));
});

/// Fetches a single admin user by id — shared by the detail screen and the
/// edit route (which needs the existing record to prefill the form).
final adminUserDetailProvider = FutureProvider.autoDispose.family<AdminUser, int>((ref, id) {
  return ref.watch(adminUserRepositoryProvider).show(id);
});
