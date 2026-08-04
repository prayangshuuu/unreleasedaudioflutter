import '../../models/user.dart';

enum AuthStatus { initial, unauthenticated, twoFactorRequired, authenticated }

class AuthState {
  final AuthStatus status;
  final AppUser? user;

  /// Set only while [status] is [AuthStatus.twoFactorRequired].
  final String? challengeToken;
  final String? twoFactorMethod; // 'email' | 'totp'

  final bool isLoading;
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.challengeToken,
    this.twoFactorMethod,
    this.isLoading = false,
    this.errorMessage,
  });

  bool get isAuthenticated => status == AuthStatus.authenticated && user != null;

  AuthState copyWith({
    AuthStatus? status,
    AppUser? user,
    String? challengeToken,
    String? twoFactorMethod,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      challengeToken: challengeToken ?? this.challengeToken,
      twoFactorMethod: twoFactorMethod ?? this.twoFactorMethod,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
