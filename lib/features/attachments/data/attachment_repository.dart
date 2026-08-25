import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/providers/core_providers.dart';
import 'models/attachment.dart';
import 'models/upload_authorization.dart';

/// Data access for attachments. Talks only to [ApiClient] for the two
/// backend calls in the flow (upload-url, finalize) plus delete — never
/// for the R2 PUT itself, which is [R2Uploader]'s job (CLAUDE.md Phase 7
/// section 24).
///
/// Per the documented per-type field rules (CLAUDE.md Phase 7 section 2 /
/// Phase 13B): RECORDING sends only `inquiryId`. PHOTO/DOCUMENT send
/// exactly one of `propertyId` or `inquiryId` — never both — the caller
/// decides which (the original property-photo flow uses `propertyId`;
/// the lightweight ADMIN call-capture flow uses `inquiryId` since no
/// property exists yet). DOCUMENT also always sends `documentType`.
/// Disallowed/absent fields are omitted from the JSON entirely, never
/// sent as null.
class AttachmentRepository {
  AttachmentRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<UploadAuthorization> requestUploadUrl({
    required AttachmentType attachmentType,
    String? propertyId,
    String? inquiryId,
    DocumentType? documentType,
    required String fileName,
    required String mimeType,
    required int fileSizeBytes,
    bool isPrimary = false,
  }) async {
    final data = await _apiClient.post(
      '/attachments/upload-url',
      data: {
        ..._scopeFields(attachmentType: attachmentType, propertyId: propertyId, inquiryId: inquiryId, documentType: documentType),
        'fileName': fileName,
        'mimeType': mimeType,
        'fileSizeBytes': fileSizeBytes,
        'isPrimary': isPrimary,
      },
    );
    return UploadAuthorization.fromJson(data as Map<String, dynamic>);
  }

  Future<Attachment> finalize({
    required AttachmentType attachmentType,
    String? propertyId,
    String? inquiryId,
    DocumentType? documentType,
    required String fileName,
    required String mimeType,
    required int fileSizeBytes,
    required String r2ObjectKey,
    bool isPrimary = false,
  }) async {
    final data = await _apiClient.post(
      '/attachments',
      data: {
        ..._scopeFields(attachmentType: attachmentType, propertyId: propertyId, inquiryId: inquiryId, documentType: documentType),
        'fileName': fileName,
        'mimeType': mimeType,
        'fileSizeBytes': fileSizeBytes,
        'r2ObjectKey': r2ObjectKey,
        'isPrimary': isPrimary,
      },
    );
    return Attachment.fromJson(data as Map<String, dynamic>);
  }

  Future<void> delete(String attachmentId) async {
    await _apiClient.delete('/attachments/$attachmentId');
  }

  Map<String, dynamic> _scopeFields({
    required AttachmentType attachmentType,
    String? propertyId,
    String? inquiryId,
    DocumentType? documentType,
  }) {
    return switch (attachmentType) {
      AttachmentType.recording => {
          'attachmentType': 'RECORDING',
          'inquiryId': inquiryId,
        },
      AttachmentType.photo => {
          'attachmentType': 'PHOTO',
          'propertyId': ?propertyId,
          'inquiryId': ?inquiryId,
        },
      AttachmentType.document => {
          'attachmentType': 'DOCUMENT',
          'propertyId': ?propertyId,
          'inquiryId': ?inquiryId,
          'documentType': documentType?.toApi(),
        },
    };
  }
}

final attachmentRepositoryProvider = Provider<AttachmentRepository>((ref) {
  return AttachmentRepository(ref.watch(apiClientProvider));
});
