/// Application role, per the backend's `User.role` enum. Used only to
/// tailor UX — the backend remains the sole authority on permissions
/// (CLAUDE.md section 12).
enum AppUserRole {
  admin,
  employee;

  static AppUserRole? fromApi(String? value) {
    switch (value) {
      case 'ADMIN':
        return AppUserRole.admin;
      case 'EMPLOYEE':
        return AppUserRole.employee;
      default:
        return null;
    }
  }

  String toApi() => switch (this) {
        AppUserRole.admin => 'ADMIN',
        AppUserRole.employee => 'EMPLOYEE',
      };

  /// Display-only label. An unrecognized/missing role must never be shown
  /// as if it were a known one — callers handle `null` separately rather
  /// than defaulting into a specific role's label (CLAUDE.md section 12).
  String get label => switch (this) {
        AppUserRole.admin => 'Admin',
        AppUserRole.employee => 'Employee',
      };
}

/// Per the backend's `User.userType` enum (openapi.yaml). Only
/// `APPLICATION_USER` and `MASTER` can ever be the *authenticated* session
/// here — CUSTOMER has no login flow (CLAUDE.md section 3) — but the full
/// enum is modeled so an unexpected value degrades to `applicationUser`
/// rather than being misread as one of the other two.
enum AppUserType {
  applicationUser,
  master;

  static AppUserType fromApi(String? value) => switch (value) {
        'MASTER' => AppUserType.master,
        _ => AppUserType.applicationUser,
      };

  String toApi() => switch (this) {
        AppUserType.applicationUser => 'APPLICATION_USER',
        AppUserType.master => 'MASTER',
      };
}

/// Mirrors the backend's `User` schema (openapi.yaml components.schemas.User)
/// for the authenticated user. Fields not needed by the client are
/// intentionally omitted rather than guessed.
///
/// A MASTER session (Phase 15B) is also represented by this class even
/// though `/master-auth/login`'s `MasterLoginResponse` carries no `user`
/// object at all — see [AppUser.master].
class AppUser {
  const AppUser({
    required this.id,
    required this.userId,
    required this.name,
    required this.role,
    this.userType = AppUserType.applicationUser,
    this.email,
  });

  final String id;
  final String? userId;
  final String name;
  final AppUserRole? role;
  final AppUserType userType;
  final String? email;

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String,
      userId: json['userId'] as String?,
      name: json['name'] as String,
      role: AppUserRole.fromApi(json['role'] as String?),
      userType: AppUserType.fromApi(json['userType'] as String?),
      email: json['email'] as String?,
    );
  }

  /// Synthetic local identity for a MASTER session. `MasterLoginResponse`
  /// returns only `accessToken`/`tokenScope` — no id/name/email — so there
  /// is no backend data to mirror here; `name` is a fixed local UI label,
  /// never sent back to the backend or treated as authoritative data.
  factory AppUser.master() => const AppUser(
        id: '',
        userId: null,
        name: 'Master Admin',
        role: null,
        userType: AppUserType.master,
        email: null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'name': name,
        'role': role?.toApi(),
        'userType': userType.toApi(),
        'email': email,
      };

  bool get isAdmin => role == AppUserRole.admin;
  bool get isMaster => userType == AppUserType.master;
}
