import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/providers/core_providers.dart';
import 'models/login_response.dart';

/// Data access for authentication. Talks only to [ApiClient] — never to
/// Dio/http directly (CLAUDE.md section 7).
class AuthRepository {
  AuthRepository(this._apiClient);

  final ApiClient _apiClient;

  /// POST /auth/login — ADMIN or EMPLOYEE only (openapi.yaml `/auth/login`).
  /// `username` is the backend's `users.user_id`.
  Future<LoginResult> login({required String username, required String password}) async {
    final data = await _apiClient.post(
      '/auth/login',
      data: {'username': username, 'password': password},
    );
    return LoginResult.fromJson(data as Map<String, dynamic>);
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(apiClientProvider));
});
