/// Status, per the backend's `Customer.status` enum.
enum CustomerStatus {
  active,
  inactive,
  blocked;

  static CustomerStatus? fromApi(String? value) => switch (value) {
        'ACTIVE' => CustomerStatus.active,
        'INACTIVE' => CustomerStatus.inactive,
        'BLOCKED' => CustomerStatus.blocked,
        _ => null,
      };

  /// Display-only. An unrecognized/missing status is never shown as if it
  /// were a known one (CLAUDE.md section 12/18).
  String get label => switch (this) {
        CustomerStatus.active => 'Active',
        CustomerStatus.inactive => 'Inactive',
        CustomerStatus.blocked => 'Blocked',
      };
}

/// A master customer record, matching openapi.yaml `components.schemas.Customer`
/// exactly — a dedicated schema (distinct from `User`) returned by
/// `GET /customers`, `GET /customers/{id}` and `POST /customers`.
class Customer {
  const Customer({
    required this.id,
    required this.name,
    this.email,
    this.mobile,
    this.alternateMobile,
    this.address,
    this.city,
    this.state,
    this.pincode,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String name;
  final String? email;
  final String? mobile;
  final String? alternateMobile;
  final String? address;
  final String? city;
  final String? state;
  final String? pincode;
  final CustomerStatus? status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String?,
      mobile: json['mobile'] as String?,
      alternateMobile: json['alternateMobile'] as String?,
      address: json['address'] as String?,
      city: json['city'] as String?,
      state: json['state'] as String?,
      pincode: json['pincode'] as String?,
      status: CustomerStatus.fromApi(json['status'] as String?),
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'] as String) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt'] as String) : null,
    );
  }
}
