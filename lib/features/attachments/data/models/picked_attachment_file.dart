import 'dart:typed_data';

/// A file the user has already selected and validated (extension/MIME/
/// size), held in memory before upload. Lets a screen collect files
/// (e.g. ADMIN's lightweight inquiry capture — CLAUDE.md Phase 13B Part
/// 6) before the entity they'll be attached to exists, then upload once
/// that entity's id is available.
class PickedAttachmentFile {
  const PickedAttachmentFile({required this.fileName, required this.bytes, required this.mimeType});

  final String fileName;
  final Uint8List bytes;
  final String mimeType;

  int get sizeBytes => bytes.length;
}
