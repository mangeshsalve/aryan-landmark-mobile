import 'inquiry.dart';

/// Matches openapi.yaml `components.schemas.InquiryMatch` exactly — an
/// opposite-type inquiry scored against the source inquiry
/// (`GET /inquiries/{inquiryId}/matches`), bidirectional as of Phase 19A:
/// for a SELLER source, entries are matching BUYER inquiries; for a BUYER
/// source, entries are matching SELLER inquiries. `inquiryType`/
/// `propertyId` are additive Phase 19A fields.
///
/// `city`/`state`/`pincode`/`locality` (replacing the old BUYER-only
/// `preferredCity`/`preferredPincode`) are populated for BOTH match types
/// now — unlike the old fields, these are meaningful regardless of
/// whether the matched entry is BUYER or SELLER. The backend computes
/// `matchingScore` (pincode 30% mandatory gate + location
/// (city/locality, MAX not summed) 50% + budget 20%, only candidates
/// >= 70 returned); Flutter only displays it, never recalculates it
/// (CLAUDE.md Phase 12 Part 2/10, Phase 19B).
class InquiryMatch {
  const InquiryMatch({
    required this.inquiryId,
    required this.customerId,
    required this.customerName,
    required this.matchingScore,
    this.inquiryType,
    this.customerMobile,
    this.propertyId,
    this.city,
    this.state,
    this.pincode,
    this.locality,
    this.maxBudget,
  });

  final String inquiryId;

  /// Which side this match is — BUYER or SELLER (Phase 19A).
  final InquiryType? inquiryType;
  final String customerId;
  final String customerName;
  final String? customerMobile;

  /// The matched inquiry's property, if any. Populated for
  /// `inquiryType=SELLER` matches (fetch `GET /properties/{propertyId}`
  /// for full detail); null for `inquiryType=BUYER` matches.
  final String? propertyId;

  /// Populated for both BUYER and SELLER matches.
  final String? city;
  final String? state;
  final String? pincode;
  final String? locality;

  /// Still BUYER-only — null for an `inquiryType=SELLER` match.
  final double? maxBudget;
  final int matchingScore;

  factory InquiryMatch.fromJson(Map<String, dynamic> json) {
    return InquiryMatch(
      inquiryId: json['inquiryId'] as String,
      inquiryType: InquiryType.fromApi(json['inquiryType'] as String?),
      customerId: json['customerId'] as String,
      customerName: json['customerName'] as String,
      customerMobile: json['customerMobile'] as String?,
      propertyId: json['propertyId'] as String?,
      city: json['city'] as String?,
      state: json['state'] as String?,
      pincode: json['pincode'] as String?,
      locality: json['locality'] as String?,
      maxBudget: (json['maxBudget'] as num?)?.toDouble(),
      matchingScore: (json['matchingScore'] as num).toInt(),
    );
  }
}
