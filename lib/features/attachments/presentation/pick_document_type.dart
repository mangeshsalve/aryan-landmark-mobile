import 'package:flutter/material.dart';

import '../data/models/attachment.dart';

/// DOCUMENT uploads require `documentType` (CLAUDE.md Phase 10 Part J /
/// api-conventions.md "Attachment rules"). Shared by every screen that
/// offers an "Add Document" action.
Future<DocumentType?> pickDocumentType(BuildContext context) {
  return showDialog<DocumentType>(
    context: context,
    builder: (context) => SimpleDialog(
      title: const Text('Document Type'),
      children: [
        for (final type in DocumentType.values)
          SimpleDialogOption(
            onPressed: () => Navigator.of(context).pop(type),
            child: Text(type.label),
          ),
      ],
    ),
  );
}
