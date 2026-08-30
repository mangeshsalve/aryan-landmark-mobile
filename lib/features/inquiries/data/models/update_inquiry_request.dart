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
    this.city,
    this.state,
    this.pincode,
    this.locality,
  });

  final String? customerId;
  final String? propertyId;
  final InquiryType? type;
  final InquiryPriority? priority;
  final InquiryStatus? status;
  final String? externalReference;
  final String? remarks;

  /// Unified location fields (replacing the old BUYER-only
  /// preferredCity/preferredPincode) — only meaningful to send for a
  /// BUYER inquiry. For a SELLER inquiry, the backend ignores these
  /// whenever propertyId changes in the same request (re-synced from the
  /// newly-linked property instead) — see CLAUDE.md's location-sync notes.
  final String? city;
  final String? state;
  final String? pincode;
  final String? locality;

  Map<String, dynamic> toJson() {
    return {
      if (customerId != null) 'customerId': customerId,
      if (propertyId != null) 'propertyId': propertyId,
      if (type != null) 'type': type!.toApi(),
      if (priority != null) 'priority': priority!.toApi(),
      if (status != null) 'status': status!.toApi(),
      if (externalReference != null && externalReference!.isNotEmpty) 'externalReference': externalReference,
      if (remarks != null && remarks!.isNotEmpty) 'remarks': remarks,
      if (city != null && city!.isNotEmpty) 'city': city,
      if (state != null && state!.isNotEmpty) 'state': state,
      if (pincode != null && pincode!.isNotEmpty) 'pincode': pincode,
      if (locality != null && locality!.isNotEmpty) 'locality': locality,
    };
  }
}
