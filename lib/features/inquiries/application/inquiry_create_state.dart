import '../data/models/inquiry.dart';

enum InquiryCreateStatus { idle, submitting, success, error }

class InquiryCreateState {
  const InquiryCreateState({this.status = InquiryCreateStatus.idle, this.errorMessage, this.createdInquiry});

  final InquiryCreateStatus status;
  final String? errorMessage;
  final Inquiry? createdInquiry;
}
