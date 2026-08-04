import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_providers.dart';
import '../../models/paginated.dart';
import 'label_team_models.dart';

/// Wraps `/labels/{label}/invitations` and `/invitations/{invitation}`.
class LabelInvitationRepository {
  final ApiClient _client;

  LabelInvitationRepository(this._client);

  Future<Paginated<LabelInvitation>> list(String labelId, {int page = 1}) async {
    final data = await _client.get('/labels/$labelId/invitations', query: {'page': page});
    return Paginated.fromJson(data as Map<String, dynamic>, LabelInvitation.fromJson);
  }

  Future<LabelInvitation> invite(
    String labelId, {
    required String email,
    required String role,
    String? accessScope,
    List<int>? allowedArtistIds,
    Map<String, bool>? permissions,
    int? templateId,
  }) async {
    final data = await _client.post('/labels/$labelId/invitations', data: {
      'email': email,
      'role': role,
      if (accessScope != null) 'access_scope': accessScope,
      if (allowedArtistIds != null) 'allowed_artist_ids': allowedArtistIds,
      if (permissions != null) 'permissions': permissions,
      if (templateId != null) 'template_id': templateId,
    });
    return LabelInvitation.fromJson(data as Map<String, dynamic>);
  }

  Future<LabelInvitation> show(int invitationId) async {
    final data = await _client.get('/invitations/$invitationId');
    return LabelInvitation.fromJson(data as Map<String, dynamic>);
  }

  Future<void> revoke(int invitationId) => _client.delete('/invitations/$invitationId');

  Future<LabelInvitation> resend(int invitationId) async {
    final data = await _client.post('/invitations/$invitationId/resend');
    return LabelInvitation.fromJson(data as Map<String, dynamic>);
  }

  /// Accepts an invitation by its emailed token. The caller's own email must
  /// match the invite. Returns the resulting label membership.
  Future<LabelMember> accept(String token) async {
    final data = await _client.post('/invitations/accept', data: {'token': token});
    return LabelMember.fromJson(data as Map<String, dynamic>);
  }
}

final labelInvitationRepositoryProvider = Provider<LabelInvitationRepository>((ref) {
  return LabelInvitationRepository(ref.watch(apiClientProvider));
});
