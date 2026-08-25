import 'package:flutter/material.dart';

import '../../application/attachment_upload_state.dart';

/// Shows the current pick/upload/finalize state. Only meaningful while
/// busy or after a failure — success is handled by the caller (refresh +
/// reset), so nothing renders for `idle`/`success` (CLAUDE.md Phase 7
/// section 9: never show false progress).
class AttachmentUploadStatusView extends StatelessWidget {
  const AttachmentUploadStatusView({super.key, required this.state});

  final AttachmentUploadState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    switch (state.status) {
      case AttachmentUploadStatus.idle:
      case AttachmentUploadStatus.success:
        return const SizedBox.shrink();
      case AttachmentUploadStatus.selecting:
        return const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: LinearProgressIndicator());
      case AttachmentUploadStatus.uploading:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Uploading ${state.fileName ?? ''}…', style: theme.textTheme.bodyMedium),
              const SizedBox(height: 4),
              state.progress != null
                  ? LinearProgressIndicator(value: state.progress!.clamp(0, 1))
                  : const LinearProgressIndicator(),
              if (state.progress != null) ...[
                const SizedBox(height: 4),
                Text('${(state.progress! * 100).clamp(0, 100).toStringAsFixed(0)}%', style: theme.textTheme.bodySmall),
              ],
            ],
          ),
        );
      case AttachmentUploadStatus.finalizing:
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Finalizing…'),
              SizedBox(height: 4),
              LinearProgressIndicator(),
            ],
          ),
        );
      case AttachmentUploadStatus.error:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(state.errorMessage ?? 'Upload failed.', style: TextStyle(color: theme.colorScheme.error)),
        );
    }
  }
}
