enum InquiryPublicToggleStatus { idle, submitting, error }

class InquiryPublicToggleState {
  const InquiryPublicToggleState({this.status = InquiryPublicToggleStatus.idle, this.errorMessage});

  final InquiryPublicToggleStatus status;
  final String? errorMessage;
}
