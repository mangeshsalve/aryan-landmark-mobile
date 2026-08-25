import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Minimal debug-only request logging.
///
/// Deliberately logs only method, path, status code and duration — never
/// headers or body, since the `Authorization` header and request bodies
/// (e.g. login passwords) must never be logged (CLAUDE.md section 17).
class SafeLogInterceptor extends Interceptor {
  final _startTimes = <RequestOptions, DateTime>{};

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _startTimes[options] = DateTime.now();
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _log(response.requestOptions, response.statusCode);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _log(err.requestOptions, err.response?.statusCode);
    handler.next(err);
  }

  void _log(RequestOptions options, int? statusCode) {
    if (!kDebugMode) return;
    final start = _startTimes.remove(options);
    final durationMs = start == null ? '?' : DateTime.now().difference(start).inMilliseconds;
    debugPrint('[API] ${options.method} ${options.path} -> $statusCode (${durationMs}ms)');
  }
}
