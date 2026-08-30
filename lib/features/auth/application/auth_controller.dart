import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/providers/core_providers.dart';
import '../data/auth_repository.dart';
import '../data/models/app_user.dart';
import 'auth_state.dart';

/// Owns authentication state for the whole app: session restore, login,
/// logout, and forced logout on 401. UI and routing both read this via
/// [authControllerProvider] rather than talking to storage/network
/// directly (CLAUDE.md section 7).
class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    // Kick off session restore without blocking the initial synchronous
    // state — the router shows a splash/initial state until this resolves.
    Future.microtask(_restoreSession);
    return const AuthState(status: AuthStatus.initial);
  }

  Future<void> _restoreSession() async {
    final secureStorage = ref.read(secureStorageServiceProvider);
    final token = await secureStorage.readAccessToken();
    final userJson = await secureStorage.readUserJson();

    if (token != null && token.isNotEmpty && userJson != null) {
      try {
        final user = AppUser.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
        state = AuthState(status: AuthStatus.authenticated, user: user);
        return;
      } catch (_) {
        // Corrupt/incompatible stored session — fall through and clear it.
        await secureStorage.clearSession();
      }
    }
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  /// [asMaster] routes to `/master-auth/login` instead of `/auth/login`
  /// (CLAUDE.md Phase 15B) — same form, different backend endpoint and
  /// response shape. Defaults to false so every existing ADMIN/EMPLOYEE
  /// call site is unaffected.
  Future<void> login({required String email, required String password, bool asMaster = false}) async {
    state = const AuthState(status: AuthStatus.authenticating);
    try {
      final repository = ref.read(authRepositoryProvider);
      final String accessToken;
      final AppUser user;
      if (asMaster) {
        final result = await repository.loginMaster(email: email, password: password);
        accessToken = result.accessToken;
        user = AppUser.master();
      } else {
        final result = await repository.login(email: email, password: password);
        accessToken = result.accessToken;
        user = result.user;
      }

      final secureStorage = ref.read(secureStorageServiceProvider);
      await secureStorage.saveSession(
        accessToken: accessToken,
        userJson: jsonEncode(user.toJson()),
      );

      state = AuthState(status: AuthStatus.authenticated, user: user);
    } on AppException catch (e) {
      state = AuthState(status: AuthStatus.unauthenticated, errorMessage: e.message);
    } catch (_) {
      // Never leave the form stuck on "authenticating" — fall back to a
      // sanitized message even for an unmapped/unexpected failure.
      state = AuthState(status: AuthStatus.unauthenticated, errorMessage: const UnknownException().message);
    }
  }

  Future<void> logout() async {
    final secureStorage = ref.read(secureStorageServiceProvider);
    await secureStorage.clearSession();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  /// Invoked by [ApiClient]'s auth interceptor when the backend responds
  /// 401, meaning the stored token is no longer valid.
  void forceLogout() {
    ref.read(secureStorageServiceProvider).clearSession();
    state = const AuthState(
      status: AuthStatus.unauthenticated,
      errorMessage: 'Your session has expired. Please sign in again.',
    );
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(AuthController.new);
