/// Matches openapi.yaml `components.schemas.InquiryMatch` exactly — one
/// BUYER inquiry scored against a SELLER inquiry's associated property
/// (`GET /inquiries/{inquiryId}/matches`). The backend computes
/// `matchingScore` (location 50% + pincode 30% + budget 20%, only
/// candidates >= 70 returned); Flutter only displays it, never
/// recalculates it (CLAUDE.md Phase 12 Part 2/10).
class InquiryMatch {
  const InquiryMatch({
    required this.inquiryId,
    required this.customerId,
    required this.customerName,
    required this.matchingScore,
    this.customerMobile,
    this.preferredCity,
    this.preferredPincode,
    this.maxBudget,
  });

  final String inquiryId;
  final String customerId;
  final String customerName;
  final String? customerMobile;
  final String? preferredCity;
  final String? preferredPincode;
  final double? maxBudget;
  final int matchingScore;

  factory InquiryMatch.fromJson(Map<String, dynamic> json) {
    return InquiryMatch(
      inquiryId: json['inquiryId'] as String,
      customerId: json['customerId'] as String,
      customerName: json['customerName'] as String,
      customerMobile: json['customerMobile'] as String?,
      preferredCity: json['preferredCity'] as String?,
      preferredPincode: json['preferredPincode'] as String?,
      maxBudget: (json['maxBudget'] as num?)?.toDouble(),
      matchingScore: (json['matchingScore'] as num).toInt(),
    );
  }
}
