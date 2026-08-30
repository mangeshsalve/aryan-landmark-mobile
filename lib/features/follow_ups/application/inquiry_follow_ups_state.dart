import '../data/models/follow_up.dart';

enum InquiryFollowUpsStatus { loading, data, empty, error }

class InquiryFollowUpsState {
  const InquiryFollowUpsState({
    this.status = InquiryFollowUpsStatus.loading,
    this.followUps = const [],
    this.errorMessage,
  });

  final InquiryFollowUpsStatus status;
  final List<FollowUp> followUps;
  final String? errorMessage;
}
