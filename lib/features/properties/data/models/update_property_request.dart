import 'create_property_request.dart';
import 'property.dart';

/// Matches openapi.yaml `components.schemas.UpdatePropertyRequest` exactly —
/// `allOf: [CreatePropertyRequest]` plus `status` and `isPublic`. The
/// composed schema does not override `required`, so `propertyType` and
/// `category` remain required on update too.
///
/// `isPublic` is ADMIN-only per the schema description — "an
/// EMPLOYEE-authenticated request that includes this field is rejected."
/// Callers must leave it `null` for an EMPLOYEE session so the key is
/// omitted from the request body entirely, not just null-valued.
class UpdatePropertyRequest {
  const UpdatePropertyRequest({required this.base, this.status, this.isPublic});

  final CreatePropertyRequest base;
  final PropertyStatus? status;
  final bool? isPublic;

  Map<String, dynamic> toJson() {
    return {
      ...base.toJson(),
      if (status != null) 'status': status!.toApi(),
      if (isPublic != null) 'isPublic': isPublic,
    };
  }
}
