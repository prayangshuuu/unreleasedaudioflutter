import '../../models/user.dart';
import '../api/api_client.dart';

/// Result of [AuthRepository.login]: either a token was issued directly, or
/// a two-factor challenge must be completed first.
class LoginResult {
  final bool requiresTwoFactor;
  final String? token;
  final AppUser? user;
  final String? challengeToken;
  final String? method;

  LoginResult.authenticated(this.token, this.user)
      : requiresTwoFactor = false,
        challengeToken = null,
        method = null;

  LoginResult.twoFactorRequired(this.challengeToken, this.method)
      : requiresTwoFactor = true,
        token = null,
        user = null;
}

class AuthRepository {
  final ApiClient _client;

  AuthRepository(this._client);

  Future<LoginResult> login({
    required String email,
    required String password,
    String deviceName = 'trackflow-mobile',
  }) async {
    final data = await _client.post('/auth/login', data: {
      'email': email,
      'password': password,
      'device_name': deviceName,
    }) as Map<String, dynamic>;

    if (data['requires_two_factor'] == true) {
      return LoginResult.twoFactorRequired(
        data['challenge_token'] as String,
        data['method'] as String,
      );
    }

    return LoginResult.authenticated(
      data['token'] as String,
      AppUser.fromJson(data['user'] as Map<String, dynamic>),
    );
  }

  Future<LoginResult> verifyTwoFactor({
    required String challengeToken,
    String? code,
    String? recoveryCode,
  }) async {
    final data = await _client.post('/auth/two-factor-challenge', data: {
      'challenge_token': challengeToken,
      if (code != null) 'code': code,
      if (recoveryCode != null) 'recovery_code': recoveryCode,
    }) as Map<String, dynamic>;

    return LoginResult.authenticated(
      data['token'] as String,
      AppUser.fromJson(data['user'] as Map<String, dynamic>),
    );
  }

  Future<AppUser> me() async {
    final data = await _client.get('/auth/me');
    return AppUser.fromJson(data as Map<String, dynamic>);
  }

  Future<void> logout() async {
    try {
      await _client.post('/auth/logout');
    } catch (_) {
      // Token might already be invalid server-side; local state is cleared
      // by the caller regardless.
    }
  }
}
