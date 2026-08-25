import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../data/attachment_file_types.dart';
import '../data/attachment_repository.dart';
import '../data/models/attachment.dart';
import '../data/models/picked_attachment_file.dart';
import '../data/r2_uploader.dart';
import 'attachment_upload_state.dart';

/// Orchestrates the full attachment flow — pick, request upload
/// authorization, PUT raw bytes to R2, finalize — as a single focused
/// controller reused by recording/photo/document uploads across
/// inquiries and properties (CLAUDE.md Phase 7 section 23). Only one
/// upload is tracked at a time; callers should call [reset] when
/// navigating away.
///
/// [pick] and [uploadPicked] split the flow into its two phases so a
/// screen can validate a file is selected *before* the entity it will be
/// attached to exists (CLAUDE.md Phase 13B Part 6 — ADMIN must pick a
/// call recording before the lightweight inquiry, and thus its id, is
/// created). [pickAndUpload] composes both for the common single-shot
/// case and is unchanged in behavior for existing callers.
class AttachmentUploadController extends Notifier<AttachmentUploadState> {
  @override
  AttachmentUploadState build() => const AttachmentUploadState();

  void reset() => state = const AttachmentUploadState();

  /// Pure pick + validate (extension/MIME/size) — no upload, no shared
  /// [state] mutation, so a caller can hold multiple picked files locally
  /// (e.g. one recording plus several photos) before uploading any of
  /// them. Returns `(file: null, error: null)` if the user cancelled.
  Future<({PickedAttachmentFile? file, String? error})> pick(AttachmentType attachmentType) async {
    final FilePickerResult? picked;
    try {
      picked = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: AttachmentFileTypes.allowedExtensions(attachmentType),
        withData: true,
      );
    } catch (_) {
      return (file: null, error: 'Could not open the file picker.');
    }

    if (picked == null || picked.files.isEmpty) return (file: null, error: null);

    final file = picked.files.single;
    final bytes = file.bytes;
    if (bytes == null) return (file: null, error: 'Could not read the selected file.');

    final mimeType = AttachmentFileTypes.mimeTypeFor(attachmentType, file.name);
    if (mimeType == null) {
      return (
        file: null,
        error: 'Unsupported file type. Allowed: ${AttachmentFileTypes.allowedExtensions(attachmentType).join(', ')}.',
      );
    }

    if (bytes.length > AttachmentFileTypes.maxSizeBytes) {
      return (file: null, error: 'This file is larger than the 25 MB limit.');
    }

    return (file: PickedAttachmentFile(fileName: file.name, bytes: bytes, mimeType: mimeType), error: null);
  }

  Future<bool> pickAndUpload({
    required AttachmentType attachmentType,
    String? propertyId,
    String? inquiryId,
    DocumentType? documentType,
    bool isPrimary = false,
  }) async {
    if (state.isBusy) return false; // Prevent starting a second upload while one is in flight.

    state = const AttachmentUploadState(status: AttachmentUploadStatus.selecting);
    final result = await pick(attachmentType);

    if (result.error != null) {
      state = AttachmentUploadState(status: AttachmentUploadStatus.error, errorMessage: result.error);
      return false;
    }
    if (result.file == null) {
      state = const AttachmentUploadState(); // User cancelled — back to idle, no error.
      return false;
    }

    return uploadPicked(
      result.file!,
      attachmentType: attachmentType,
      propertyId: propertyId,
      inquiryId: inquiryId,
      documentType: documentType,
      isPrimary: isPrimary,
    );
  }

  /// Uploads a file already returned by [pick]. Same request-url → R2 PUT
  /// → finalize sequence as [pickAndUpload]; only the source of the bytes
  /// differs.
  Future<bool> uploadPicked(
    PickedAttachmentFile file, {
    required AttachmentType attachmentType,
    String? propertyId,
    String? inquiryId,
    DocumentType? documentType,
    bool isPrimary = false,
  }) async {
    if (state.isBusy) return false;

    state = AttachmentUploadState(
      status: AttachmentUploadStatus.uploading,
      fileName: file.fileName,
      fileSizeBytes: file.sizeBytes,
      progress: 0,
    );

    try {
      final repository = ref.read(attachmentRepositoryProvider);
      if (kDebugMode) {
        debugPrint('[Attachment] Requesting upload authorization — mimeType=${file.mimeType}, bytes=${file.sizeBytes}');
      }
      final authorization = await repository.requestUploadUrl(
        attachmentType: attachmentType,
        propertyId: propertyId,
        inquiryId: inquiryId,
        documentType: documentType,
        fileName: file.fileName,
        mimeType: file.mimeType,
        fileSizeBytes: file.sizeBytes,
        isPrimary: isPrimary,
      );
      if (kDebugMode) {
        final host = Uri.tryParse(authorization.uploadUrl)?.host ?? 'unknown-host';
        debugPrint('[Attachment] Upload authorization received — host=$host');
      }

      await ref.read(r2UploaderProvider).upload(
            uploadUrl: authorization.uploadUrl,
            bytes: file.bytes,
            mimeType: file.mimeType,
            onProgress: (sent, total) {
              state = AttachmentUploadState(
                status: AttachmentUploadStatus.uploading,
                fileName: file.fileName,
                fileSizeBytes: file.sizeBytes,
                progress: total > 0 ? sent / total : null,
              );
            },
          );

      if (kDebugMode) {
        debugPrint('[Attachment] R2 upload complete — finalizing');
      }
      state = AttachmentUploadState(
        status: AttachmentUploadStatus.finalizing,
        fileName: file.fileName,
        fileSizeBytes: file.sizeBytes,
      );

      final attachment = await repository.finalize(
        attachmentType: attachmentType,
        propertyId: propertyId,
        inquiryId: inquiryId,
        documentType: documentType,
        fileName: file.fileName,
        mimeType: file.mimeType,
        fileSizeBytes: file.sizeBytes,
        r2ObjectKey: authorization.r2ObjectKey,
        isPrimary: isPrimary,
      );
      if (kDebugMode) {
        debugPrint('[Attachment] Finalize succeeded — attachmentId=${attachment.id}');
      }

      state = AttachmentUploadState(status: AttachmentUploadStatus.success, createdAttachment: attachment);
      return true;
    } on AppException catch (e) {
      // If the R2 PUT already succeeded but finalize failed, the
      // attachment is NOT created — this is reported as a failure as-is,
      // never treated as success (CLAUDE.md section 11).
      if (kDebugMode) {
        debugPrint('[Attachment] Upload flow failed — ${e.runtimeType}: ${e.message}');
      }
      state = AttachmentUploadState(status: AttachmentUploadStatus.error, fileName: file.fileName, errorMessage: e.message);
      return false;
    } catch (_) {
      state = AttachmentUploadState(
        status: AttachmentUploadStatus.error,
        fileName: file.fileName,
        errorMessage: const UnknownException().message,
      );
      return false;
    }
  }
}

final attachmentUploadControllerProvider = NotifierProvider<AttachmentUploadController, AttachmentUploadState>(
  AttachmentUploadController.new,
);
