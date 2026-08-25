/// Matches openapi.yaml `components.schemas.CreateCustomerRequest` exactly.
/// `name` is the only required field; everything else is optional.
/// `createdBy` is derived server-side from the JWT — never sent by the client.
class CreateCustomerRequest {
  const CreateCustomerRequest({
    required this.name,
    this.email,
    this.mobile,
    this.alternateMobile,
    this.address,
    this.city,
    this.state,
    this.pincode,
  });

  final String name;
  final String? email;
  final String? mobile;
  final String? alternateMobile;
  final String? address;
  final String? city;
  final String? state;
  final String? pincode;

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      if (email != null && email!.isNotEmpty) 'email': email,
      if (mobile != null && mobile!.isNotEmpty) 'mobile': mobile,
      if (alternateMobile != null && alternateMobile!.isNotEmpty) 'alternateMobile': alternateMobile,
      if (address != null && address!.isNotEmpty) 'address': address,
      if (city != null && city!.isNotEmpty) 'city': city,
      if (state != null && state!.isNotEmpty) 'state': state,
      if (pincode != null && pincode!.isNotEmpty) 'pincode': pincode,
    };
  }
}
