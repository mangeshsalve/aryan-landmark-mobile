enum InquiryUpdateStatus { idle, submitting, success, error }

class InquiryUpdateState {
  const InquiryUpdateState({this.status = InquiryUpdateStatus.idle, this.errorMessage});

  final InquiryUpdateStatus status;
  final String? errorMessage;
}
