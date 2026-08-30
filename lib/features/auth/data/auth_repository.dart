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
  /// `email` is the backend's `users.email`.
  Future<LoginResult> login({required String email, required String password}) async {
    final data = await _apiClient.post(
      '/auth/login',
      data: {'email': email, 'password': password},
    );
    return LoginResult.fromJson(data as Map<String, dynamic>);
  }

  /// POST /master-auth/login — MASTER only (openapi.yaml
  /// `/master-auth/login`). Same request shape as [login]; the response
  /// carries no `user` object (CLAUDE.md Phase 15B).
  Future<MasterLoginResult> loginMaster({required String email, required String password}) async {
    final data = await _apiClient.post(
      '/master-auth/login',
      data: {'email': email, 'password': password},
    );
    return MasterLoginResult.fromJson(data as Map<String, dynamic>);
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(apiClientProvider));
});
