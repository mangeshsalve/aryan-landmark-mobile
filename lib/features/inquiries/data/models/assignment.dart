import 'inquiry.dart';

/// Matches openapi.yaml `components.schemas.Assignment` exactly — a
/// read-only assignment-history row. Phase 18A added `assignedFrom`/
/// `assignedTo` — minimal `{id, name}` display identities (the same
/// `UserSummary` shape as `Inquiry.handledBy`/`assignedTo`, modeled here
/// via the existing [InquiryUserSummary]) — alongside the original
/// `assignedFromUserId`/`assignedToUserId` raw ids, which are kept since
/// other code may still rely on the id fields. `assignedFrom` is null for
/// the first-ever assignment of an inquiry (nothing to reassign from).
class Assignment {
  const Assignment({
    required this.id,
    required this.inquiryId,
    required this.assignedToUserId,
    required this.assignedTo,
    required this.assignedAt,
    this.assignedFromUserId,
    this.assignedFrom,
    this.reason,
  });

  final String id;
  final String inquiryId;
  final String? assignedFromUserId;
  final InquiryUserSummary? assignedFrom;
  final String assignedToUserId;
  final InquiryUserSummary assignedTo;
  final DateTime assignedAt;
  final String? reason;

  factory Assignment.fromJson(Map<String, dynamic> json) {
    return Assignment(
      id: json['id'] as String,
      inquiryId: json['inquiryId'] as String,
      assignedFromUserId: json['assignedFromUserId'] as String?,
      assignedFrom:
          json['assignedFrom'] != null ? InquiryUserSummary.fromJson(json['assignedFrom'] as Map<String, dynamic>) : null,
      assignedToUserId: json['assignedToUserId'] as String,
      assignedTo: InquiryUserSummary.fromJson(json['assignedTo'] as Map<String, dynamic>),
      assignedAt: DateTime.parse(json['assignedAt'] as String),
      reason: json['reason'] as String?,
    );
  }
}
