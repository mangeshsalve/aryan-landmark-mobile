enum InquiryDeleteStatus { idle, deleting, error }

class InquiryDeleteState {
  const InquiryDeleteState({this.status = InquiryDeleteStatus.idle, this.errorMessage});

  final InquiryDeleteStatus status;
  final String? errorMessage;
}
