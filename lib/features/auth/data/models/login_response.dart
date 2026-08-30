import 'app_user.dart';

/// Mirrors `LoginResponse.data` from openapi.yaml. No refresh token is
/// issued — the backend intentionally uses a simple JWT model
/// (CLAUDE.md section 5).
class LoginResult {
  const LoginResult({required this.accessToken, required this.user});

  final String accessToken;
  final AppUser user;

  factory LoginResult.fromJson(Map<String, dynamic> json) {
    return LoginResult(
      accessToken: json['accessToken'] as String,
      user: AppUser.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}

/// Mirrors `MasterLoginResponse.data` from openapi.yaml. Unlike
/// [LoginResult], no `user` is returned — a MASTER session's local identity
/// is synthesized via [AppUser.master] instead (CLAUDE.md Phase 15B).
class MasterLoginResult {
  const MasterLoginResult({required this.accessToken});

  final String accessToken;

  factory MasterLoginResult.fromJson(Map<String, dynamic> json) {
    return MasterLoginResult(accessToken: json['accessToken'] as String);
  }
}
