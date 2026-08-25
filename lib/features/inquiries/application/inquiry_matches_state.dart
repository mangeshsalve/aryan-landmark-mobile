import '../data/models/inquiry_match.dart';

enum InquiryMatchesStatus { initial, loading, success, empty, error }

class InquiryMatchesState {
  const InquiryMatchesState({this.status = InquiryMatchesStatus.initial, this.matches = const [], this.errorMessage});

  final InquiryMatchesStatus status;
  final List<InquiryMatch> matches;
  final String? errorMessage;
}
