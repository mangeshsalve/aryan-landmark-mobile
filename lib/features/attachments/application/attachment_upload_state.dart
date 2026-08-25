import '../data/models/attachment.dart';

enum AttachmentUploadStatus { idle, selecting, uploading, finalizing, success, error }

class AttachmentUploadState {
  const AttachmentUploadState({
    this.status = AttachmentUploadStatus.idle,
    this.fileName,
    this.fileSizeBytes,
    this.progress,
    this.errorMessage,
    this.createdAttachment,
  });

  final AttachmentUploadStatus status;
  final String? fileName;
  final int? fileSizeBytes;

  /// 0.0–1.0, or `null` while progress can't be determined (show an
  /// indeterminate indicator rather than a fake percentage).
  final double? progress;
  final String? errorMessage;
  final Attachment? createdAttachment;

  bool get isBusy =>
      status == AttachmentUploadStatus.selecting ||
      status == AttachmentUploadStatus.uploading ||
      status == AttachmentUploadStatus.finalizing;
}
