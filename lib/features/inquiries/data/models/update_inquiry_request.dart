import 'inquiry.dart';

/// Matches openapi.yaml `components.schemas.UpdateInquiryRequest` exactly —
/// every field optional. `handledByUserId`/`assignedToUserId` are
/// deliberately excluded from this model: the contract provides a
/// dedicated `POST /inquiries/{id}/assign` endpoint (with history
/// tracking) for reassignment, so the general edit form doesn't also
/// touch `assignedToUserId` through this path. `submittedAt` is never
/// settable here — backend-managed only (CLAUDE.md Phase 6 section 17).
///
/// Only non-null fields are serialized, so an untouched field is never
/// sent as `null` and can't accidentally clear a value server-side.
class UpdateInquiryRequest {
  const UpdateInquiryRequest({
    this.customerId,
    this.propertyId,
    this.type,
    this.priority,
    this.status,
    this.externalReference,
    this.remarks,
  });

  final String? customerId;
  final String? propertyId;
  final InquiryType? type;
  final InquiryPriority? priority;
  final InquiryStatus? status;
  final String? externalReference;
  final String? remarks;

  Map<String, dynamic> toJson() {
    return {
      if (customerId != null) 'customerId': customerId,
      if (propertyId != null) 'propertyId': propertyId,
      if (type != null) 'type': type!.toApi(),
      if (priority != null) 'priority': priority!.toApi(),
      if (status != null) 'status': status!.toApi(),
      if (externalReference != null && externalReference!.isNotEmpty) 'externalReference': externalReference,
      if (remarks != null && remarks!.isNotEmpty) 'remarks': remarks,
    };
  }
}
