import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_providers.dart';
import '../../models/user.dart';

class ProfileRepository {
  final ApiClient _client;

  ProfileRepository(this._client);

  Future<AppUser> updateProfile({required String name, required String email}) async {
    final data = await _client.patch('/profile', data: {'name': name, 'email': email});
    return AppUser.fromJson(data as Map<String, dynamic>);
  }

  Future<AppUser> updatePhoto(String filePath) async {
    final data = await _client.multipart('/profile/photo', files: {'photo': filePath});
    return AppUser.fromJson(data as Map<String, dynamic>);
  }

  Future<AppUser> deletePhoto() async {
    final data = await _client.delete('/profile/photo');
    return AppUser.fromJson(data as Map<String, dynamic>);
  }

  Future<void> updatePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) {
    return _client.post('/profile/password', data: {
      'current_password': currentPassword,
      'password': password,
      'password_confirmation': passwordConfirmation,
    });
  }

  Future<void> deleteAccount(String password) {
    return _client.delete('/profile', data: {'password': password});
  }

  Future<void> exportData() => _client.post('/profile/export');

  Future<void> updateTwoFactorMethod(String method) {
    return _client.patch('/profile/security/two-factor-method', data: {'two_factor_method': method});
  }

  Future<void> downloadRecoveryCodes(String savePath) {
    return _client.download('/profile/security/recovery-codes/pdf', savePath);
  }
}

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(ref.watch(apiClientProvider));
});
