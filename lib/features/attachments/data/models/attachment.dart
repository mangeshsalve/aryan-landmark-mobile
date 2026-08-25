/// Matches openapi.yaml `components.schemas.AttachmentType` exactly.
enum AttachmentType {
  photo,
  document,
  recording;

  static AttachmentType? fromApi(String? value) => switch (value) {
        'PHOTO' => AttachmentType.photo,
        'DOCUMENT' => AttachmentType.document,
        'RECORDING' => AttachmentType.recording,
        _ => null,
      };

  String toApi() => switch (this) {
        AttachmentType.photo => 'PHOTO',
        AttachmentType.document => 'DOCUMENT',
        AttachmentType.recording => 'RECORDING',
      };
}

/// Matches openapi.yaml `components.schemas.DocumentType` exactly. Not
/// currently exposed by any upload UI (document upload is out of scope
/// this phase — CLAUDE.md Phase 7 section 17), kept only so the model
/// layer can round-trip a `documentType` if ever present on a fetched
/// Attachment.
enum DocumentType {
  sevenTwelve,
  saleDeed,
  propertyCard,
  noc,
  other;

  static DocumentType? fromApi(String? value) => switch (value) {
        'SEVEN_TWELVE' => DocumentType.sevenTwelve,
        'SALE_DEED' => DocumentType.saleDeed,
        'PROPERTY_CARD' => DocumentType.propertyCard,
        'NOC' => DocumentType.noc,
        'OTHER' => DocumentType.other,
        _ => null,
      };

  String toApi() => switch (this) {
        DocumentType.sevenTwelve => 'SEVEN_TWELVE',
        DocumentType.saleDeed => 'SALE_DEED',
        DocumentType.propertyCard => 'PROPERTY_CARD',
        DocumentType.noc => 'NOC',
        DocumentType.other => 'OTHER',
      };

  String get label => switch (this) {
        DocumentType.sevenTwelve => '7/12 Extract',
        DocumentType.saleDeed => 'Sale Deed',
        DocumentType.propertyCard => 'Property Card',
        DocumentType.noc => 'NOC',
        DocumentType.other => 'Other',
      };
}

/// Matches openapi.yaml `components.schemas.Attachment`. `r2Bucket`,
/// `r2ObjectKey` and `uploadedBy` are intentionally not modeled — they're
/// storage internals this app never needs to display or act on
/// (CLAUDE.md Phase 7 section 12/13); `fileUrl` (backend-provided) is the
/// only URL ever used.
class Attachment {
  const Attachment({
    required this.id,
    required this.attachmentType,
    required this.fileName,
    required this.mimeType,
    required this.fileSizeBytes,
    required this.isPrimary,
    required this.displayOrder,
    this.propertyId,
    this.inquiryId,
    this.documentType,
    this.fileUrl,
    this.createdAt,
  });

  final String id;
  final String? propertyId;
  final String? inquiryId;
  final AttachmentType attachmentType;
  final DocumentType? documentType;
  final String fileName;
  final String mimeType;
  final int fileSizeBytes;
  final String? fileUrl;
  final bool isPrimary;
  final int displayOrder;
  final DateTime? createdAt;

  factory Attachment.fromJson(Map<String, dynamic> json) {
    return Attachment(
      id: json['id'] as String,
      propertyId: json['propertyId'] as String?,
      inquiryId: json['inquiryId'] as String?,
      attachmentType: AttachmentType.fromApi(json['attachmentType'] as String?) ?? AttachmentType.document,
      documentType: DocumentType.fromApi(json['documentType'] as String?),
      fileName: json['fileName'] as String,
      mimeType: json['mimeType'] as String,
      fileSizeBytes: (json['fileSizeBytes'] as num).toInt(),
      fileUrl: json['fileUrl'] as String?,
      isPrimary: json['isPrimary'] as bool? ?? false,
      displayOrder: (json['displayOrder'] as num?)?.toInt() ?? 0,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'] as String) : null,
    );
  }
}
