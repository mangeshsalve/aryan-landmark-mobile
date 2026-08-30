import '../../../auth/data/models/app_user.dart';
import 'managed_user.dart';

/// Matches openapi.yaml `components.schemas.UpdateApplicationUserRequest`
/// exactly — everything optional. Excludes `userId` (not editable) and
/// `password` (no password-reset flow exists yet). `role` stays restricted
/// to ADMIN/EMPLOYEE by the [AppUserRole] type — MASTER can never be
/// assigned here either (CLAUDE.md Phase 15B Part 7).
class UpdateApplicationUserRequest {
  const UpdateApplicationUserRequest({
    this.name,
    this.email,
    this.mobile,
    this.alternateMobile,
    this.address,
    this.city,
    this.state,
    this.pincode,
    this.role,
    this.status,
  });

  final String? name;
  final String? email;
  final String? mobile;
  final String? alternateMobile;
  final String? address;
  final String? city;
  final String? state;
  final String? pincode;
  final AppUserRole? role;
  final ApplicationUserStatus? status;

  Map<String, dynamic> toJson() {
    return {
      if (name != null && name!.isNotEmpty) 'name': name,
      if (email != null && email!.isNotEmpty) 'email': email,
      if (mobile != null && mobile!.isNotEmpty) 'mobile': mobile,
      if (alternateMobile != null && alternateMobile!.isNotEmpty) 'alternateMobile': alternateMobile,
      if (address != null && address!.isNotEmpty) 'address': address,
      if (city != null && city!.isNotEmpty) 'city': city,
      if (state != null && state!.isNotEmpty) 'state': state,
      if (pincode != null && pincode!.isNotEmpty) 'pincode': pincode,
      if (role != null) 'role': role!.toApi(),
      if (status != null) 'status': status!.toApi(),
    };
  }
}
