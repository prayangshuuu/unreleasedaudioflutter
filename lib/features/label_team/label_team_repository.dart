import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_providers.dart';
import '../../models/paginated.dart';
import 'label_team_models.dart';

/// Wraps `/labels/{label}/users` (team membership) and
/// `/labels/{label}/permission-templates`. [labelId] is always the label's
/// `public_id` (the route-model-binding key on the backend), not its
/// numeric id.
class LabelTeamRepository {
  final ApiClient _client;

  LabelTeamRepository(this._client);

  Future<Paginated<LabelMember>> listMembers(String labelId, {int page = 1}) async {
    final data = await _client.get('/labels/$labelId/users', query: {'page': page});
    return Paginated.fromJson(data as Map<String, dynamic>, LabelMember.fromJson);
  }

  /// Attaches an *existing* user by email. 404s if no such user exists — use
  /// the invitations flow to onboard someone who isn't registered yet.
  Future<LabelMember> attachMember(
    String labelId, {
    required String email,
    required String role,
    Map<String, bool>? permissions,
  }) async {
    final data = await _client.post('/labels/$labelId/users', data: {
      'email': email,
      'role': role,
      if (permissions != null) 'permissions': permissions,
    });
    return LabelMember.fromJson(data as Map<String, dynamic>);
  }

  Future<LabelMember> showMember(String labelId, int userId) async {
    final data = await _client.get('/labels/$labelId/users/$userId');
    return LabelMember.fromJson(data as Map<String, dynamic>);
  }

  Future<LabelMember> updateMember(
    String labelId,
    int userId, {
    required String role,
    required String status,
    Map<String, bool>? permissions,
  }) async {
    final data = await _client.patch('/labels/$labelId/users/$userId', data: {
      'role': role,
      'status': status,
      if (permissions != null) 'permissions': permissions,
    });
    return LabelMember.fromJson(data as Map<String, dynamic>);
  }

  Future<LabelMember> updatePermissions(
    String labelId,
    int userId, {
    required Map<String, bool> permissions,
    bool hasOverride = false,
    String? overrideStartsAt,
    String? overrideEndsAt,
    String? overrideReason,
  }) async {
    final data = await _client.patch('/labels/$labelId/users/$userId/permissions', data: {
      'permissions': permissions,
      'has_override': hasOverride,
      if (overrideStartsAt != null) 'override_starts_at': overrideStartsAt,
      if (overrideEndsAt != null) 'override_ends_at': overrideEndsAt,
      if (overrideReason != null) 'override_reason': overrideReason,
    });
    return LabelMember.fromJson(data as Map<String, dynamic>);
  }

  Future<void> removeMember(String labelId, int userId) => _client.delete('/labels/$labelId/users/$userId');

  /// Not paginated server-side — `LabelUserApiController::templates` returns
  /// a plain array.
  Future<List<PermissionTemplate>> listTemplates(String labelId) async {
    final data = await _client.get('/labels/$labelId/permission-templates');
    return (data as List).map((e) => PermissionTemplate.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<PermissionTemplate> createTemplate(
    String labelId, {
    required String name,
    required Map<String, bool> permissions,
  }) async {
    final data = await _client.post('/labels/$labelId/permission-templates', data: {
      'name': name,
      'permissions': permissions,
    });
    return PermissionTemplate.fromJson(data as Map<String, dynamic>);
  }

  Future<PermissionTemplate> updateTemplate(
    String labelId,
    int templateId, {
    required String name,
    required Map<String, bool> permissions,
  }) async {
    final data = await _client.patch('/labels/$labelId/permission-templates/$templateId', data: {
      'name': name,
      'permissions': permissions,
    });
    return PermissionTemplate.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deleteTemplate(String labelId, int templateId) =>
      _client.delete('/labels/$labelId/permission-templates/$templateId');
}

final labelTeamRepositoryProvider = Provider<LabelTeamRepository>((ref) {
  return LabelTeamRepository(ref.watch(apiClientProvider));
});
