
/// Central place to point the app at the UnreleasedAudio backend.
///
/// Override at build/run time with:
///   flutter run --dart-define=API_BASE_URL=https://unreleasedaudio.com/api/v1
class ApiConfig {
  ApiConfig._();

  static const String _override = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;

    return 'https://unreleasedaudio.com/api/v1';
  }

  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
