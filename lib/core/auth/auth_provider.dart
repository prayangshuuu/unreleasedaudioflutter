import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/user.dart';
import '../api/api_client.dart';
import '../api/api_exception.dart';
import '../api/api_providers.dart';
import 'auth_repository.dart';
import 'auth_state.dart';
import 'token_storage.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(apiClientProvider));
});

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    repository: ref.watch(authRepositoryProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
    apiClient: ref.watch(apiClientProvider),
  );
});

/// Convenience for screens only ever reached while authenticated (i.e.
/// everything behind the router's auth guard) — avoids null-checking
/// `authProvider.user` in every single feature screen.
final authProviderUserOrThrow = Provider<AppUser>((ref) {
  final user = ref.watch(authProvider.select((s) => s.user));
  if (user == null) {
    throw StateError('authProviderUserOrThrow read before a user was authenticated.');
  }
  return user;
});

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;
  final TokenStorage _tokenStorage;

  AuthNotifier({
    required AuthRepository repository,
    required TokenStorage tokenStorage,
    required ApiClient apiClient,
  })  : _repository = repository,
        _tokenStorage = tokenStorage,
        super(const AuthState()) {
    apiClient.unauthorizedStream.listen((_) => _forceLogout());
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    final token = await _tokenStorage.readToken();
    if (token == null) {
      state = state.copyWith(status: AuthStatus.unauthenticated);
      return;
    }

    try {
      final user = await _repository.me();
      state = state.copyWith(status: AuthStatus.authenticated, user: user);
    } catch (_) {
      await _tokenStorage.deleteToken();
      state = state.copyWith(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> login({required String email, required String password}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final result = await _repository.login(email: email, password: password);

      if (result.requiresTwoFactor) {
        state = state.copyWith(
          status: AuthStatus.twoFactorRequired,
          challengeToken: result.challengeToken,
          twoFactorMethod: result.method,
          isLoading: false,
          clearError: true,
        );
        return;
      }

      await _tokenStorage.writeToken(result.token!);
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: result.user,
        isLoading: false,
        clearError: true,
      );
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
    }
  }

  Future<void> verifyTwoFactor({String? code, String? recoveryCode}) async {
    if (state.challengeToken == null) return;

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final result = await _repository.verifyTwoFactor(
        challengeToken: state.challengeToken!,
        code: code,
        recoveryCode: recoveryCode,
      );

      await _tokenStorage.writeToken(result.token!);
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: result.user,
        isLoading: false,
        clearError: true,
      );
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
    }
  }

  void cancelTwoFactor() {
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  Future<void> logout() async {
    await _repository.logout();
    await _tokenStorage.deleteToken();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  Future<void> _forceLogout() async {
    await _tokenStorage.deleteToken();
    state = const AuthState(
      status: AuthStatus.unauthenticated,
      errorMessage: 'Your session expired. Please log in again.',
    );
  }

  /// Call after updating the profile elsewhere so cached user data stays fresh.
  Future<void> refreshUser() async {
    try {
      final user = await _repository.me();
      state = state.copyWith(user: user);
    } catch (_) {
      // Non-fatal — keep the last known user.
    }
  }
}
