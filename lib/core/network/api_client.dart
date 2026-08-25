import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../errors/error_mapper.dart';
import '../storage/secure_storage_service.dart';
import 'auth_interceptor.dart';
import 'safe_log_interceptor.dart';

/// The single centralized entry point for all backend HTTP communication.
///
/// Feature repositories call through this client rather than constructing
/// their own `Dio`/`http` instances, so base URL, headers, auth, timeouts
/// and error handling live in exactly one place (CLAUDE.md section 7).
///
/// Every method unwraps the backend's `{"success":true,"data":...}`
/// envelope and returns just the `data` payload; failures are always
/// thrown as a sanitized [AppException] (see error_mapper.dart), never a
/// raw [DioException].
class ApiClient {
  ApiClient({
    required SecureStorageService secureStorage,
    required void Function() onUnauthorized,
    Dio? dio,
  }) : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppConfig.apiBaseUrl,
                connectTimeout: AppConfig.connectTimeout,
                receiveTimeout: AppConfig.receiveTimeout,
                headers: const {'Content-Type': 'application/json'},
              ),
            ) {
    _dio.interceptors.addAll([
      AuthInterceptor(secureStorage: secureStorage, onUnauthorized: onUnauthorized),
      SafeLogInterceptor(),
    ]);
  }

  final Dio _dio;

  Future<dynamic> get(String path, {Map<String, dynamic>? queryParameters}) =>
      _unwrap(() => _dio.get(path, queryParameters: queryParameters));

  Future<dynamic> post(String path, {Object? data}) => _unwrap(() => _dio.post(path, data: data));

  Future<dynamic> put(String path, {Object? data}) => _unwrap(() => _dio.put(path, data: data));

  Future<dynamic> patch(String path, {Object? data}) => _unwrap(() => _dio.patch(path, data: data));

  Future<dynamic> delete(String path, {Object? data}) => _unwrap(() => _dio.delete(path, data: data));

  /// For paginated list endpoints, where the caller needs the backend's
  /// `pagination` object as well as `data` (CLAUDE.md section 19).
  Future<({List<dynamic> data, Map<String, dynamic>? pagination})> getList(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) {
    return _guarded(() => _dio.get(path, queryParameters: queryParameters), (body) {
      if (body is Map<String, dynamic>) {
        final data = body['data'];
        final pagination = body['pagination'];
        return (
          data: data is List ? data : const <dynamic>[],
          pagination: pagination is Map<String, dynamic> ? pagination : null,
        );
      }
      return (data: const <dynamic>[], pagination: null);
    });
  }

  Future<dynamic> _unwrap(Future<Response> Function() call) {
    return _guarded(call, (body) {
      if (body is Map<String, dynamic> && body.containsKey('data')) {
        return body['data'];
      }
      return body;
    });
  }

  Future<T> _guarded<T>(Future<Response> Function() call, T Function(dynamic body) transform) async {
    try {
      final response = await call();
      return transform(response.data);
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }
}
