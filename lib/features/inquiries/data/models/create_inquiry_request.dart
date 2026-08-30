import 'inquiry.dart';

/// Matches openapi.yaml `components.schemas.CreateInquiryRequest` exactly.
/// As of Phase 13B, nothing is required: `customerId`/`propertyId` are
/// optional/nullable, so an ADMIN can create a lightweight inquiry
/// (customerId=null, propertyId=null, type=null, status=NEW) with none of
/// them set, then attach a recording/photos/documents against the
/// returned inquiryId and assign an EMPLOYEE. `submittedAt` is never part
/// of this request — it's backend-managed, set only via
/// `POST /inquiries/{id}/submit` (CLAUDE.md Phase 6 section 14).
///
/// `handledByUserId`/`assignedToUserId` are intentionally left out of the
/// Flutter create form — both are optional/nullable here, and assignment
/// goes through the dedicated `POST /inquiries/{id}/assign` endpoint
/// instead, which also records assignment history (Phase 6 section 15,
/// Phase 13B Part 5).
class CreateInquiryRequest {
  const CreateInquiryRequest({
    this.customerId,
    this.propertyId,
    this.type,
    this.priority,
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
  final String? externalReference;
  final String? remarks;

  /// Unified location fields (replacing the old BUYER-only
  /// preferredCity/preferredPincode) — only meaningful to send for a
  /// BUYER inquiry. For a SELLER inquiry with propertyId set, the
  /// backend derives these from the linked property and ignores
  /// whatever's sent here — see CLAUDE.md's location-sync notes.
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
      if (externalReference != null && externalReference!.isNotEmpty) 'externalReference': externalReference,
      if (remarks != null && remarks!.isNotEmpty) 'remarks': remarks,
      if (city != null && city!.isNotEmpty) 'city': city,
      if (state != null && state!.isNotEmpty) 'state': state,
      if (pincode != null && pincode!.isNotEmpty) 'pincode': pincode,
      if (locality != null && locality!.isNotEmpty) 'locality': locality,
    };
  }
}
