import 'package:flutter/material.dart';

import '../../data/models/attachment.dart';
import '../open_attachment_url.dart';

/// Shows only user-useful attachment info — never `r2ObjectKey`,
/// `r2Bucket`, or `uploadedBy` (CLAUDE.md Phase 7 section 13).
///
/// RECORDING/DOCUMENT are tappable when `fileUrl` is available — they
/// open externally (there's no in-app audio/PDF player). PHOTO isn't
/// tappable here since photos are already shown inline elsewhere.
class AttachmentListTile extends StatelessWidget {
  const AttachmentListTile({super.key, required this.attachment, this.onDelete});

  final Attachment attachment;
  final VoidCallback? onDelete;

  bool get _isOpenable =>
      attachment.attachmentType != AttachmentType.photo && attachment.fileUrl != null && attachment.fileUrl!.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final subtitleParts = <String>[
      _formatSize(attachment.fileSizeBytes),
      if (attachment.createdAt != null) _formatDate(attachment.createdAt!),
      if (!_isOpenable && attachment.attachmentType != AttachmentType.photo) 'Not yet available',
    ];

    return ListTile(
      leading: Icon(_iconFor(attachment.attachmentType)),
      title: Text(attachment.fileName),
      subtitle: Text(subtitleParts.join(' • ')),
      trailing: onDelete != null
          ? IconButton(icon: const Icon(Icons.delete_outline), tooltip: 'Delete', onPressed: onDelete)
          : (_isOpenable ? const Icon(Icons.open_in_new) : null),
      onTap: _isOpenable ? () => openAttachmentUrl(attachment.fileUrl!) : null,
    );
  }

  IconData _iconFor(AttachmentType type) => switch (type) {
        AttachmentType.recording => Icons.mic_none_outlined,
        AttachmentType.photo => Icons.image_outlined,
        AttachmentType.document => Icons.description_outlined,
      };

  static String _formatSize(int bytes) {
    if (bytes >= 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    if (bytes >= 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    return '$bytes B';
  }

  static String _formatDate(DateTime dt) {
    final local = dt.toLocal();
    return '${local.year.toString().padLeft(4, '0')}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}';
  }
}
