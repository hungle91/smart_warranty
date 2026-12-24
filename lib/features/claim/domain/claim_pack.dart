import 'dart:typed_data';

const claimPackPhotoEdge = 800;
const claimPackDocumentEdge = 1600;

/// Pages taken from one PDF receipt or warranty card.
const claimPackPagesPerFile = 5;

/// Text for the PDF, already translated. `{date}`, `{name}`, `{start}`,
/// `{end}`, `{count}`, `{page}` and `{total}` are filled in by the exporter:
/// the isolate has no `BuildContext`.
class ClaimPackStrings {
  const ClaimPackStrings({
    required this.title,
    required this.generated,
    required this.owner,
    required this.product,
    required this.itemName,
    required this.brand,
    required this.model,
    required this.serial,
    required this.purchased,
    required this.retailer,
    required this.invoiceNo,
    required this.warranty,
    required this.mainWarranty,
    required this.extendedWarranty,
    required this.returnWindow,
    required this.until,
    required this.range,
    required this.fault,
    required this.dateSent,
    required this.reference,
    required this.faultPhotos,
    required this.receipt,
    required this.warrantyCard,
    required this.skippedImages,
    required this.page,
  });

  final String title;
  final String generated;
  final String owner;
  final String product;
  final String itemName;
  final String brand;
  final String model;
  final String serial;
  final String purchased;
  final String retailer;
  final String invoiceNo;
  final String warranty;
  final String mainWarranty;

  /// Names a coverage that has no label of its own.
  final String extendedWarranty;
  final String returnWindow;
  final String until;
  final String range;
  final String fault;
  final String dateSent;
  final String reference;
  final String faultPhotos;
  final String receipt;
  final String warrantyCard;
  final String skippedImages;
  final String page;
}

/// A titled block of label and value rows, then free text.
class ClaimPackSection {
  const ClaimPackSection(this.heading, this.rows, {this.text = ''});

  final String heading;
  final List<(String, String)> rows;
  final String text;
}

/// A receipt or warranty card: each page is drawn on a page of its own.
class ClaimPackDocument {
  const ClaimPackDocument(this.heading, this.pages);

  final String heading;
  final List<Uint8List> pages;
}

/// Everything the PDF shows, with every text already formatted. Images are
/// raw bytes as stored; the isolate resizes them.
class ClaimPackContent {
  const ClaimPackContent({
    required this.title,
    required this.headerLines,
    required this.sections,
    required this.photosHeading,
    required this.faultPhotos,
    required this.documents,
    required this.skippedTemplate,
    required this.pageTemplate,
    this.skippedBefore = 0,
  });

  final String title;
  final List<String> headerLines;
  final List<ClaimPackSection> sections;
  final String photosHeading;
  final List<Uint8List> faultPhotos;
  final List<ClaimPackDocument> documents;
  final String skippedTemplate;
  final String pageTemplate;

  /// Images that already failed to load before reaching the isolate.
  final int skippedBefore;
}

class ClaimPackImages {
  const ClaimPackImages({
    this.faultPhotos = const [],
    this.receipts = const [],
    this.warrantyCards = const [],
    this.skipped = 0,
  });

  final List<Uint8List> faultPhotos;

  /// One list of page images per file.
  final List<List<Uint8List>> receipts;
  final List<List<Uint8List>> warrantyCards;
  final int skipped;
}

/// A finished claim file, held in memory until it is shared or saved.
class ClaimPack {
  const ClaimPack({
    required this.pdf,
    required this.preview,
    required this.fileName,
    required this.skippedImages,
    required this.faultPhotos,
    required this.receipts,
    required this.warrantyCards,
    required this.hasSerial,
  });

  final Uint8List pdf;

  /// PNG of page 1, or null when it could not be rendered.
  final Uint8List? preview;
  final String fileName;
  final int skippedImages;

  /// What went in, for the list shown before sharing.
  final int faultPhotos;
  final int receipts;
  final int warrantyCards;
  final bool hasSerial;
}
