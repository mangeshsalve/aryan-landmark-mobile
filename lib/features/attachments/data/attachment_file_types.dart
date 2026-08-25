import 'models/attachment.dart';

/// The exact MIME types the backend allows per attachment type (CLAUDE.md
/// Phase 7 sections 7, 16), keyed by file extension since the platform's
/// own MIME detection is unreliable across devices — deriving it locally
/// from the picked file's extension avoids depending on an OS-reported
/// value and avoids adding a general-purpose `mime` package for what is a
/// small, fixed, backend-defined set.
abstract final class AttachmentFileTypes {
  static const int maxSizeBytes = 25 * 1024 * 1024; // Backend default maximum: 25 MB.

  static const Map<String, String> _recordingMimeByExtension = {
    'mp3': 'audio/mpeg',
    'm4a': 'audio/mp4',
    'wav': 'audio/wav',
    'aac': 'audio/aac',
    'ogg': 'audio/ogg',
    'webm': 'audio/webm',
  };

  static const Map<String, String> _photoMimeByExtension = {
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'webp': 'image/webp',
    'heic': 'image/heic',
  };

  static const Map<String, String> _documentMimeByExtension = {
    'pdf': 'application/pdf',
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
  };

  static Map<String, String> _mimeByExtension(AttachmentType type) => switch (type) {
        AttachmentType.recording => _recordingMimeByExtension,
        AttachmentType.photo => _photoMimeByExtension,
        AttachmentType.document => _documentMimeByExtension,
      };

  static List<String> allowedExtensions(AttachmentType type) => _mimeByExtension(type).keys.toList();

  /// Returns the exact backend-allowed MIME type for [fileName]'s
  /// extension, or `null` if the extension isn't in the allowed set for
  /// [type] — callers must reject the file rather than send an unverified
  /// MIME type to the backend.
  static String? mimeTypeFor(AttachmentType type, String fileName) {
    final dot = fileName.lastIndexOf('.');
    if (dot == -1 || dot == fileName.length - 1) return null;
    final extension = fileName.substring(dot + 1).toLowerCase();
    return _mimeByExtension(type)[extension];
  }
}
