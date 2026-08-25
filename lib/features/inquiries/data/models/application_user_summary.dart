/// Minimal projection of the `User` schema, used only to power the
/// assignment picker (`POST /inquiries/{id}/assign` needs a valid
/// APPLICATION_USER id). Not a general-purpose Users feature — see
/// `application_user_repository.dart`.
class ApplicationUserSummary {
  const ApplicationUserSummary({required this.id, required this.name, this.role});

  final String id;
  final String name;
  final String? role;

  factory ApplicationUserSummary.fromJson(Map<String, dynamic> json) {
    return ApplicationUserSummary(
      id: json['id'] as String,
      name: json['name'] as String,
      role: json['role'] as String?,
    );
  }
}
