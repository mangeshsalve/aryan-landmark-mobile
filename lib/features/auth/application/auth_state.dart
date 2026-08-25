import '../data/models/app_user.dart';

enum AuthStatus {
  /// Checking secure storage for a previously stored session.
  initial,
  authenticating,
  authenticated,
  unauthenticated,
}

class AuthState {
  const AuthState({required this.status, this.user, this.errorMessage});

  final AuthStatus status;
  final AppUser? user;
  final String? errorMessage;

  bool get isAuthenticated => status == AuthStatus.authenticated;
}
