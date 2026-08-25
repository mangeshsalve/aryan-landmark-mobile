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

/// Mirrors the backend's `User` schema (openapi.yaml components.schemas.User)
/// for the authenticated APPLICATION_USER. Fields not needed by the client
/// are intentionally omitted rather than guessed.
class AppUser {
  const AppUser({
    required this.id,
    required this.userId,
    required this.name,
    required this.role,
    this.email,
  });

  final String id;
  final String? userId;
  final String name;
  final AppUserRole? role;
  final String? email;

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String,
      userId: json['userId'] as String?,
      name: json['name'] as String,
      role: AppUserRole.fromApi(json['role'] as String?),
      email: json['email'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'name': name,
        'role': role?.toApi(),
        'email': email,
      };

  bool get isAdmin => role == AppUserRole.admin;
}
