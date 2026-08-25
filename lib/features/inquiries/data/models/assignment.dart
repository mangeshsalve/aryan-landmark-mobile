/// Matches openapi.yaml `components.schemas.Assignment` exactly — a
/// read-only assignment-history row. No display name is available for
/// `assignedToUserId`/`assignedFromUserId` in this schema (the contract
/// doesn't embed a user object here), so those render as ids.
class Assignment {
  const Assignment({
    required this.id,
    required this.inquiryId,
    required this.assignedToUserId,
    required this.assignedAt,
    this.assignedFromUserId,
    this.reason,
  });

  final String id;
  final String inquiryId;
  final String? assignedFromUserId;
  final String assignedToUserId;
  final DateTime assignedAt;
  final String? reason;

  factory Assignment.fromJson(Map<String, dynamic> json) {
    return Assignment(
      id: json['id'] as String,
      inquiryId: json['inquiryId'] as String,
      assignedFromUserId: json['assignedFromUserId'] as String?,
      assignedToUserId: json['assignedToUserId'] as String,
      assignedAt: DateTime.parse(json['assignedAt'] as String),
      reason: json['reason'] as String?,
    );
  }
}
