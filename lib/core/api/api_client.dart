import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';

import '../auth/token_storage.dart';
import 'api_config.dart';
import 'api_exception.dart';

/// Thin wrapper around Dio that:
///  - attaches the bearer token to every request (except auth/login endpoints)
///  - unwraps the backend's `{success, message, data}` / `{success, message, errors}` envelope
///  - converts failures into [ApiException]
///  - broadcasts on [unauthorizedStream] when a 401 comes back, so the auth
///    layer can clear session state without this class depending on it.
class ApiClient {
  final Dio _dio;
  final TokenStorage _tokenStorage;
  final _unauthorizedController = StreamController<void>.broadcast();

  static const _noAuthPaths = ['/auth/login', '/auth/two-factor-challenge'];

  ApiClient({TokenStorage? tokenStorage, Dio? dio})
      : _tokenStorage = tokenStorage ?? TokenStorage(),
        _dio = dio ??
            Dio(BaseOptions(
              baseUrl: ApiConfig.baseUrl,
              connectTimeout: ApiConfig.connectTimeout,
              receiveTimeout: ApiConfig.receiveTimeout,
              headers: {'Accept': 'application/json'},
            )) {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final needsAuth = !_noAuthPaths.any((p) => options.path.startsWith(p));
        if (needsAuth) {
          final token = await _tokenStorage.readToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
        }
        handler.next(options);
      },
      onError: (error, handler) {
        if (error.response?.statusCode == 401) {
          _unauthorizedController.add(null);
        }
        handler.next(error);
      },
    ));
  }

  Stream<void> get unauthorizedStream => _unauthorizedController.stream;

  Dio get raw => _dio;

  void dispose() => _unauthorizedController.close();

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) =>
      _request(() => _dio.get(path, queryParameters: query));

  Future<dynamic> post(String path, {dynamic data}) =>
      _request(() => _dio.post(path, data: data));

  Future<dynamic> put(String path, {dynamic data}) =>
      _request(() => _dio.put(path, data: data));

  Future<dynamic> patch(String path, {dynamic data}) =>
      _request(() => _dio.patch(path, data: data));

  Future<dynamic> delete(String path, {dynamic data}) =>
      _request(() => _dio.delete(path, data: data));

  /// Multipart upload/update. [fields] are plain form fields; [files] map a
  /// form field name to a local file path. Use `files: {'audio': [path1, path2]}`
  /// shape via [multiFiles] for array-style fields like `licenses[]`.
  Future<dynamic> multipart(
    String path, {
    Map<String, dynamic> fields = const {},
    Map<String, String> files = const {},
    Map<String, List<String>> multiFiles = const {},
    String method = 'POST',
  }) async {
    final formMap = <String, dynamic>{...fields};

    for (final entry in files.entries) {
      formMap[entry.key] = await MultipartFile.fromFile(entry.value);
    }
    for (final entry in multiFiles.entries) {
      formMap[entry.key] = await Future.wait(
        entry.value.map((p) => MultipartFile.fromFile(p)),
      );
    }

    final formData = FormData.fromMap(formMap);

    return _request(() {
      if (method == 'PUT' || method == 'PATCH') {
        // Laravel needs a spoofed method for multipart PUT/PATCH.
        formData.fields.add(MapEntry('_method', method));
        return _dio.post(path, data: formData);
      }
      return _dio.post(path, data: formData);
    });
  }

  /// Downloads a binary response (PDF/CSV/image) to [savePath].
  Future<void> download(String path, String savePath, {Map<String, dynamic>? query}) async {
    try {
      final token = await _tokenStorage.readToken();
      await _dio.download(
        path,
        savePath,
        queryParameters: query,
        options: Options(headers: {
          if (token != null) 'Authorization': 'Bearer $token',
        }),
      );
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  Future<dynamic> _request(Future<Response> Function() call) async {
    try {
      final response = await call();
      final body = response.data;

      if (body is Map && body['success'] == false) {
        throw _fromBody(body, response.statusCode);
      }

      if (body is Map && body.containsKey('data')) {
        return body['data'];
      }
      return body;
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  ApiException _toApiException(DioException e) {
    final response = e.response;
    if (response?.data is Map) {
      return _fromBody(response!.data as Map, response.statusCode);
    }

    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      return ApiException(message: 'Could not reach the server. Check your connection.');
    }
    if (e.error is SocketException) {
      return ApiException(message: 'No internet connection.');
    }

    return ApiException(
      message: e.message ?? 'Something went wrong. Please try again.',
      statusCode: response?.statusCode,
    );
  }

  ApiException _fromBody(Map body, int? statusCode) {
    final errorsRaw = body['errors'];
    final errors = <String, List<String>>{};
    if (errorsRaw is Map) {
      errorsRaw.forEach((key, value) {
        if (value is List) {
          errors[key.toString()] = value.map((v) => v.toString()).toList();
        } else if (value != null) {
          errors[key.toString()] = [value.toString()];
        }
      });
    }

    return ApiException(
      message: body['message']?.toString() ?? 'Something went wrong.',
      statusCode: statusCode,
      errors: errors,
    );
  }
}
