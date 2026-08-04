/// Thrown for any failed API call. [errors] mirrors the backend's Laravel
/// validation-error shape: `{ field: [messages] }`, when present.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, List<String>> errors;

  ApiException({
    required this.message,
    this.statusCode,
    this.errors = const {},
  });

  /// First error message for a given field, if any.
  String? fieldError(String field) => errors[field]?.first;

  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isValidationError => statusCode == 422;

  @override
  String toString() => message;
}
