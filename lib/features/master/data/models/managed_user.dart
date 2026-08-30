import '../../../auth/data/models/app_user.dart';

/// Matches openapi.yaml `components.schemas.User.status` exactly.
enum ApplicationUserStatus {
  active,
  inactive,
  blocked;

  static ApplicationUserStatus? fromApi(String? value) => switch (value) {
        'ACTIVE' => ApplicationUserStatus.active,
        'INACTIVE' => ApplicationUserStatus.inactive,
        'BLOCKED' => ApplicationUserStatus.blocked,
        _ => null,
      };

  String toApi() => switch (this) {
        ApplicationUserStatus.active => 'ACTIVE',
        ApplicationUserStatus.inactive => 'INACTIVE',
        ApplicationUserStatus.blocked => 'BLOCKED',
      };

  String get label => switch (this) {
        ApplicationUserStatus.active => 'Active',
        ApplicationUserStatus.inactive => 'Inactive',
        ApplicationUserStatus.blocked => 'Blocked',
      };
}

/// An ADMIN/EMPLOYEE user record as managed by MASTER (Phase 15B). Matches
/// openapi.yaml `components.schemas.User` exactly — the same shape as the
/// authenticated-user identity, but here describing someone else's account.
/// `GET /master/users` is scoped to userType=APPLICATION_USER rows only, so
/// `userType` itself isn't modeled here — it's never anything else.
class ManagedUser {
  const ManagedUser({
    required this.id,
    required this.name,
    this.userId,
    this.role,
    this.email,
    this.mobile,
    this.status,
  });

  final String id;
  final String? userId;
  final String name;
  final AppUserRole? role;
  final String? email;
  final String? mobile;
  final ApplicationUserStatus? status;

  factory ManagedUser.fromJson(Map<String, dynamic> json) {
    return ManagedUser(
      id: json['id'] as String,
      userId: json['userId'] as String?,
      name: json['name'] as String,
      role: AppUserRole.fromApi(json['role'] as String?),
      email: json['email'] as String?,
      mobile: json['mobile'] as String?,
      status: ApplicationUserStatus.fromApi(json['status'] as String?),
    );
  }
}
