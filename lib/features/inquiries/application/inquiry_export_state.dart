enum InquiryExportStatus { idle, generating, error }

class InquiryExportState {
  const InquiryExportState({this.status = InquiryExportStatus.idle, this.errorMessage});

  final InquiryExportStatus status;
  final String? errorMessage;
}
