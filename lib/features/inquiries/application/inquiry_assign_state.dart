enum InquiryAssignStatus { idle, submitting, success, error }

class InquiryAssignState {
  const InquiryAssignState({this.status = InquiryAssignStatus.idle, this.errorMessage});

  final InquiryAssignStatus status;
  final String? errorMessage;
}
