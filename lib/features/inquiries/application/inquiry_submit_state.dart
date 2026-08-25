enum InquirySubmitStatus { idle, submitting, success, error }

class InquirySubmitState {
  const InquirySubmitState({this.status = InquirySubmitStatus.idle, this.errorMessage});

  final InquirySubmitStatus status;
  final String? errorMessage;
}
