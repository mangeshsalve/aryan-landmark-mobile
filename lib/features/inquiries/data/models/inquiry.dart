import '../../../attachments/data/models/attachment.dart';
import '../../../properties/data/models/property.dart';

/// Matches openapi.yaml `components.schemas.InquiryStatus` exactly.
enum InquiryStatus {
  newInquiry,
  inProgress,
  onHold,
  completed,
  cancelled;

  static InquiryStatus? fromApi(String? value) => switch (value) {
        'NEW' => InquiryStatus.newInquiry,
        'IN_PROGRESS' => InquiryStatus.inProgress,
        'ON_HOLD' => InquiryStatus.onHold,
        'COMPLETED' => InquiryStatus.completed,
        'CANCELLED' => InquiryStatus.cancelled,
        _ => null,
      };

  String toApi() => switch (this) {
        InquiryStatus.newInquiry => 'NEW',
        InquiryStatus.inProgress => 'IN_PROGRESS',
        InquiryStatus.onHold => 'ON_HOLD',
        InquiryStatus.completed => 'COMPLETED',
        InquiryStatus.cancelled => 'CANCELLED',
      };

  String get label => switch (this) {
        InquiryStatus.newInquiry => 'New',
        InquiryStatus.inProgress => 'In Progress',
        InquiryStatus.onHold => 'On Hold',
        InquiryStatus.completed => 'Completed',
        InquiryStatus.cancelled => 'Cancelled',
      };
}

/// Matches openapi.yaml `components.schemas.InquiryPriority` exactly.
enum InquiryPriority {
  low,
  medium,
  high,
  urgent;

  static InquiryPriority? fromApi(String? value) => switch (value) {
        'LOW' => InquiryPriority.low,
        'MEDIUM' => InquiryPriority.medium,
        'HIGH' => InquiryPriority.high,
        'URGENT' => InquiryPriority.urgent,
        _ => null,
      };

  String toApi() => switch (this) {
        InquiryPriority.low => 'LOW',
        InquiryPriority.medium => 'MEDIUM',
        InquiryPriority.high => 'HIGH',
        InquiryPriority.urgent => 'URGENT',
      };

  String get label => switch (this) {
        InquiryPriority.low => 'Low',
        InquiryPriority.medium => 'Medium',
        InquiryPriority.high => 'High',
        InquiryPriority.urgent => 'Urgent',
      };
}

/// Matches openapi.yaml `components.schemas.InquiryType` exactly.
/// Introduced in Phase 11/12, replacing the prior free-text `type` field —
/// this is the actual typed representation used to gate the Find Matches
/// action, and to pick its direction (BUYER ⇄ SELLER matching is
/// bidirectional as of Phase 19A/19B).
enum InquiryType {
  buyer,
  seller;

  static InquiryType? fromApi(String? value) => switch (value) {
        'BUYER' => InquiryType.buyer,
        'SELLER' => InquiryType.seller,
        _ => null,
      };

  String toApi() => switch (this) {
        InquiryType.buyer => 'BUYER',
        InquiryType.seller => 'SELLER',
      };

  String get label => switch (this) {
        InquiryType.buyer => 'Buyer',
        InquiryType.seller => 'Seller',
      };
}

/// Matches openapi.yaml `components.schemas.UserSummary` exactly — the
/// minimal id/name embedded as `Inquiry.handledBy`/`assignedTo` (Phase 14A).
class InquiryUserSummary {
  const InquiryUserSummary({required this.id, required this.name});

  final String id;
  final String name;

  factory InquiryUserSummary.fromJson(Map<String, dynamic> json) {
    return InquiryUserSummary(
      id: json['id'] as String,
      name: json['name'] as String,
    );
  }
}

/// The `customer` object embedded in `InquiryDetailResponse` is documented
/// as the `User` schema (not `Customer`) — a real, existing shape
/// difference in the contract, not a Flutter assumption. Only the fields
/// useful for display are modeled.
class InquiryCustomerSummary {
  const InquiryCustomerSummary({required this.id, required this.name, this.email, this.mobile});

  final String id;
  final String name;
  final String? email;
  final String? mobile;

  factory InquiryCustomerSummary.fromJson(Map<String, dynamic> json) {
    return InquiryCustomerSummary(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String?,
      mobile: json['mobile'] as String?,
    );
  }
}

/// Matches openapi.yaml `components.schemas.Inquiry` exactly, plus the
/// detail-only `customer`/`property`/`attachments` that
/// `InquiryDetailResponse` composes in (absent on plain list items).
///
/// `customerName` (Phase 20B) is present on both list and detail
/// responses — unlike `customer` (the full embedded summary, detail-only)
/// — always present in the payload but nullable for a lightweight inquiry
/// with no linked customer.
class Inquiry {
  const Inquiry({
    required this.id,
    required this.inquiryNumber,
    required this.customerId,
    required this.priority,
    required this.status,
    required this.isPublic,
    this.customerName,
    this.propertyId,
    this.type,
    this.externalReference,
    this.handledByUserId,
    this.assignedToUserId,
    this.handledBy,
    this.assignedTo,
    this.remarks,
    this.submittedAt,
    this.createdAt,
    this.updatedAt,
    this.city,
    this.state,
    this.pincode,
    this.locality,
    this.maxBudget,
    this.customer,
    this.property,
    this.attachments = const [],
  });

  final String id;
  final String inquiryNumber;

  /// Nullable since Phase 13B — a lightweight ADMIN-captured inquiry has
  /// no customer yet, set later by an EMPLOYEE via `PATCH /inquiries/{id}`.
  final String? customerId;

  /// Display-only name for [customerId] (Phase 20B) — null for the same
  /// lightweight-inquiry reason `customerId` is null. Present on list
  /// items too, unlike the full `customer` summary below.
  final String? customerName;
  final String? propertyId;
  final InquiryType? type;
  final InquiryPriority? priority;
  final InquiryStatus? status;
  final String? externalReference;
  final String? handledByUserId;
  final String? assignedToUserId;

  /// Detail-only display identity for [handledByUserId]/[assignedToUserId]
  /// (Phase 14A) — null when unassigned or absent on list items.
  final InquiryUserSummary? handledBy;
  final InquiryUserSummary? assignedTo;
  final String? remarks;
  final bool isPublic;

  /// Unified location fields (replacing the old BUYER-only
  /// preferredCity/preferredPincode) — used by both BUYER and SELLER now.
  /// For a SELLER inquiry, these are kept in sync with the linked
  /// property's own city/state/pincode/locality by the backend; never
  /// independently editable client-side while a property is linked.
  final String? city;
  final String? state;
  final String? pincode;

  /// Locality/area text — the fuzzy-matching signal alongside [city].
  /// For a SELLER inquiry, synced from the property's locality only
  /// (never its full address).
  final String? locality;

  /// BUYER matching preference — still BUYER-only, unchanged.
  final double? maxBudget;

  final DateTime? submittedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final InquiryCustomerSummary? customer;
  final Property? property;
  final List<Attachment> attachments;

  bool get isSubmitted => submittedAt != null;

  List<Attachment> get recordings => attachments.where((a) => a.attachmentType == AttachmentType.recording).toList();

  /// Inquiry-scoped photos/documents (Phase 13B) — distinct from a
  /// property's own `photoUrls`/`documents`, which belong to the
  /// property record, not the inquiry.
  List<Attachment> get photos => attachments.where((a) => a.attachmentType == AttachmentType.photo).toList();

  List<Attachment> get documents => attachments.where((a) => a.attachmentType == AttachmentType.document).toList();

  factory Inquiry.fromJson(Map<String, dynamic> json) {
    return Inquiry(
      id: json['id'] as String,
      inquiryNumber: json['inquiryNumber'] as String,
      customerId: json['customerId'] as String?,
      customerName: json['customerName'] as String?,
      propertyId: json['propertyId'] as String?,
      type: InquiryType.fromApi(json['type'] as String?),
      priority: InquiryPriority.fromApi(json['priority'] as String?),
      status: InquiryStatus.fromApi(json['status'] as String?),
      externalReference: json['externalReference'] as String?,
      handledByUserId: json['handledByUserId'] as String?,
      assignedToUserId: json['assignedToUserId'] as String?,
      handledBy: json['handledBy'] != null
          ? InquiryUserSummary.fromJson(json['handledBy'] as Map<String, dynamic>)
          : null,
      assignedTo: json['assignedTo'] != null
          ? InquiryUserSummary.fromJson(json['assignedTo'] as Map<String, dynamic>)
          : null,
      remarks: json['remarks'] as String?,
      isPublic: json['isPublic'] as bool? ?? false,
      city: json['city'] as String?,
      state: json['state'] as String?,
      pincode: json['pincode'] as String?,
      locality: json['locality'] as String?,
      maxBudget: (json['maxBudget'] as num?)?.toDouble(),
      submittedAt: json['submittedAt'] != null ? DateTime.tryParse(json['submittedAt'] as String) : null,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'] as String) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt'] as String) : null,
      customer: json['customer'] != null
          ? InquiryCustomerSummary.fromJson(json['customer'] as Map<String, dynamic>)
          : null,
      property: json['property'] != null ? Property.fromJson(json['property'] as Map<String, dynamic>) : null,
      attachments: _attachmentsFrom(json['attachments']),
    );
  }

  static List<Attachment> _attachmentsFrom(Object? rawAttachments) {
    if (rawAttachments is! List) return const [];
    return rawAttachments.whereType<Map<String, dynamic>>().map(Attachment.fromJson).toList();
  }
}
