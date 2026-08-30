import '../../../inquiries/data/models/inquiry.dart';
import 'follow_up.dart';

/// The minimal customer identity embedded in `TodayFollowUp.inquiry` — null
/// for a lightweight inquiry that has no customer yet (CLAUDE.md Phase 16
/// Parts 6, 11). Every consumer of [TodayFollowUp] must treat this as
/// optional.
class TodayFollowUpCustomer {
  const TodayFollowUpCustomer({required this.id, required this.name});

  final String id;
  final String name;

  factory TodayFollowUpCustomer.fromJson(Map<String, dynamic> json) {
    return TodayFollowUpCustomer(id: json['id'] as String, name: json['name'] as String);
  }
}

/// The minimal inquiry summary embedded in `TodayFollowUp` — deliberately
/// not the full `Inquiry` schema (openapi.yaml `TodayFollowUp.inquiry`).
class TodayFollowUpInquiry {
  const TodayFollowUpInquiry({required this.id, required this.inquiryNumber, this.status, this.customer});

  final String id;
  final String inquiryNumber;
  final InquiryStatus? status;
  final TodayFollowUpCustomer? customer;

  factory TodayFollowUpInquiry.fromJson(Map<String, dynamic> json) {
    return TodayFollowUpInquiry(
      id: json['id'] as String,
      inquiryNumber: json['inquiryNumber'] as String,
      status: InquiryStatus.fromApi(json['status'] as String?),
      customer:
          json['customer'] != null ? TodayFollowUpCustomer.fromJson(json['customer'] as Map<String, dynamic>) : null,
    );
  }
}

/// Matches openapi.yaml `components.schemas.TodayFollowUp` — a `FollowUp`
/// (`allOf`) plus the embedded `inquiry` summary above. Powers the
/// dashboard's Today's Follow-ups section (`GET /follow-ups/today`).
class TodayFollowUp {
  const TodayFollowUp({required this.followUp, required this.inquiry});

  final FollowUp followUp;
  final TodayFollowUpInquiry inquiry;

  factory TodayFollowUp.fromJson(Map<String, dynamic> json) {
    return TodayFollowUp(
      followUp: FollowUp.fromJson(json),
      inquiry: TodayFollowUpInquiry.fromJson(json['inquiry'] as Map<String, dynamic>),
    );
  }
}
