enum AttachmentKind {
  photo('PHOTO'),
  receipt('RECEIPT'),
  warrantyCard('WARRANTY_CARD'),
  manual('MANUAL'),
  serviceBill('SERVICE_BILL'),

  /// A photo of what is wrong, kept with a warranty claim: it always has a
  /// `serviceEventId` and never shows among the item's own files.
  faultPhoto('FAULT_PHOTO'),
  other('OTHER');

  const AttachmentKind(this.code);
  final String code;

  static AttachmentKind fromCode(String code) => values.firstWhere(
    (k) => k.code == code,
    orElse: () => AttachmentKind.other,
  );
}

enum AttachmentSource {
  camera('CAMERA'),
  gallery('GALLERY'),
  docScan('DOC_SCAN'),
  shareIntent('SHARE_INTENT'),
  file('FILE');

  const AttachmentSource(this.code);
  final String code;

  static AttachmentSource fromCode(String code) => values.firstWhere(
    (s) => s.code == code,
    orElse: () => AttachmentSource.file,
  );
}

class Attachment {
  const Attachment({
    required this.id,
    required this.itemId,
    required this.kind,
    required this.mimeType,
    required this.fileName,
    required this.blobPath,
    required this.sizeBytes,
    required this.sha256,
    required this.source,
    required this.createdAt,
    this.thumbPath,
    this.serviceEventId,
    this.deletedAt,
    this.rev = 0,
  });

  final String id;
  final String itemId;
  final String? serviceEventId;
  final AttachmentKind kind;
  final String mimeType;
  final String fileName;
  final String blobPath;
  final String? thumbPath;
  final int sizeBytes;
  final String sha256;
  final AttachmentSource source;
  final DateTime createdAt;
  final DateTime? deletedAt;
  final int rev;

  bool get isPdf => mimeType == 'application/pdf';
}

/// The picture that stands for an item.
Attachment? productPhotoOf(Iterable<Attachment> attachments) => attachments
    .where((a) => a.kind == AttachmentKind.photo && !a.isPdf)
    .firstOrNull;
