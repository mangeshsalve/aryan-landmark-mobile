import '../../../auth/data/models/app_user.dart';

/// Minimal projection of the `User` schema, used only to power the
/// assignment picker (`POST /inquiries/{id}/assign` needs a valid
/// APPLICATION_USER id). Not a general-purpose Users feature — see
/// `application_user_repository.dart`.
///
/// `role` reuses [AppUserRole] (the same enum the rest of the app parses
/// the authenticated user's role into) rather than a raw string, so the
/// picker can display "Admin"/"Employee" via its existing `.label` getter
/// instead of the API's raw `ADMIN`/`EMPLOYEE` (CLAUDE.md Phase 24A).
class ApplicationUserSummary {
  const ApplicationUserSummary({required this.id, required this.name, this.role});

  final String id;
  final String name;
  final AppUserRole? role;

  factory ApplicationUserSummary.fromJson(Map<String, dynamic> json) {
    return ApplicationUserSummary(
      id: json['id'] as String,
      name: json['name'] as String,
      role: AppUserRole.fromApi(json['role'] as String?),
    );
  }
}
