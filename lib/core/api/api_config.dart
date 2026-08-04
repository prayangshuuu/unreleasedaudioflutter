import 'dart:io' show Platform;

/// Central place to point the app at a TrackFlow backend.
///
/// Override at build/run time with:
///   flutter run --dart-define=API_BASE_URL=https://your-domain.com/api/v1
class ApiConfig {
  ApiConfig._();

  static const String _override = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;

    // Android emulator can't reach the host's localhost directly — 10.0.2.2
    // is its alias for it. iOS simulator and desktop share the host's
    // network stack, so plain localhost works there.
    if (!Platform.isAndroid) return 'http://127.0.0.1:8000/api/v1';
    return 'http://10.0.2.2:8000/api/v1';
  }

  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
