import '../data/models/assignment.dart';
import '../data/models/inquiry.dart';

enum InquiryDetailStatus { loading, success, notFound, error }

class InquiryDetailState {
  const InquiryDetailState({
    this.status = InquiryDetailStatus.loading,
    this.inquiry,
    this.assignmentHistory = const [],
    this.errorMessage,
  });

  final InquiryDetailStatus status;
  final Inquiry? inquiry;
  final List<Assignment> assignmentHistory;
  final String? errorMessage;
}
