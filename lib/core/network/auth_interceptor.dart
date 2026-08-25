import 'package:dio/dio.dart';

import '../storage/secure_storage_service.dart';

/// Attaches the stored access token to every outgoing request and notifies
/// the caller when the backend reports the session as no longer valid.
///
/// This is the single place request authorization is applied — feature
/// code must never attach the `Authorization` header itself (CLAUDE.md
/// section 7).
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required SecureStorageService secureStorage,
    required this.onUnauthorized,
  }) : _secureStorage = secureStorage;

  final SecureStorageService _secureStorage;

  /// Invoked when the backend responds 401. Wired by the app to clear the
  /// auth session and route back to login.
  final void Function() onUnauthorized;

  // Login is a public endpoint — it must never carry a stale/expired
  // token from a previous session (e.g. one not yet cleared by an
  // in-flight forceLogout()). Public property browsing (Phase 8) is
  // likewise unauthenticated per its OpenAPI contract (no `security`
  // block) and must not depend on session state either way.
  static const _unauthenticatedPaths = ['/auth/login', '/master-auth/login', '/public/properties'];

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    if (_unauthenticatedPaths.contains(options.path)) {
      handler.next(options);
      return;
    }
    final token = await _secureStorage.readAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      onUnauthorized();
    }
    handler.next(err);
  }
}
