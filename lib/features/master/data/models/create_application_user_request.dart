import '../../../auth/data/models/app_user.dart';

/// Matches openapi.yaml `components.schemas.CreateApplicationUserRequest`
/// exactly. `role` is restricted to ADMIN/EMPLOYEE by the [AppUserRole]
/// type itself — MASTER can never be created through this UI (CLAUDE.md
/// Phase 15B Part 3).
class CreateApplicationUserRequest {
  const CreateApplicationUserRequest({
    required this.name,
    required this.mobile,
    required this.password,
    required this.role,
    this.userId,
    this.email,
    this.alternateMobile,
    this.address,
    this.city,
    this.state,
    this.pincode,
  });

  final String name;
  final String mobile;
  final String password;
  final AppUserRole role;
  final String? userId;
  final String? email;
  final String? alternateMobile;
  final String? address;
  final String? city;
  final String? state;
  final String? pincode;

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'mobile': mobile,
      'password': password,
      'role': role.toApi(),
      if (userId != null && userId!.isNotEmpty) 'userId': userId,
      if (email != null && email!.isNotEmpty) 'email': email,
      if (alternateMobile != null && alternateMobile!.isNotEmpty) 'alternateMobile': alternateMobile,
      if (address != null && address!.isNotEmpty) 'address': address,
      if (city != null && city!.isNotEmpty) 'city': city,
      if (state != null && state!.isNotEmpty) 'state': state,
      if (pincode != null && pincode!.isNotEmpty) 'pincode': pincode,
    };
  }
}
