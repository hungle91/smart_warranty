import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../../../core/files/pdf_rasterizer.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/utils/result.dart';
import '../../attachments/application/attachment_share_controller.dart';
import '../../backup/domain/backup.dart' show BackupSaver;
import '../../items/domain/coverage.dart';
import '../../items/domain/item.dart';
import '../../reports/data/report_isolate.dart' show isOutOfSpace;
import '../../reports/domain/cjk_fonts.dart';
import '../../reports/domain/insurance_report.dart';
import '../../service_history/domain/claim.dart';
import '../data/claim_pack_assembler.dart';
import '../data/claim_pack_assets.dart';
import '../domain/claim_pack.dart';

class ClaimPackOptions {
  const ClaimPackOptions({
    required this.today,
    required this.locale,
    this.ownerName,
    this.cjkFonts = const [],
  });

  final DateTime today;
  final String locale;
  final String? ownerName;

  /// Downloaded CJK fonts to embed, the one whose Han glyphs win first.
  final List<FontPack> cjkFonts;
}

/// Every text of a claim file that the user typed, to tell which CJK fonts
/// it needs.
List<String> claimPackTexts(Item item, Claim claim, String? ownerName) => [
  ?ownerName,
  item.name,
  ?item.brand,
  ?item.model,
  ?item.serial,
  ?item.retailer,
  ?item.invoiceNo,
  claim.description,
  ?claim.reference,
  for (final c in item.coverages) ?c.label,
];

/// What the PDF says: the item with its full serial, its warranty and
/// coverages, the fault, then the images. Prices are left out.
ClaimPackContent claimPackContentOf(
  Item item,
  Claim claim,
  ClaimPackImages images,
  ClaimPackOptions options,
  ClaimPackStrings strings,
) {
  String date(DateTime d) => formatDate(d, options.locale);
  String until(DateTime d) => fillTemplate(strings.until, {'date': date(d)});
  List<(String, String)> filled(List<(String, String?)> rows) => [
    for (final (label, value) in rows)
      if (value != null && value.trim().isNotEmpty) (label, value.trim()),
  ];

  final owner = options.ownerName?.trim() ?? '';
  final warrantyEnd = item.warrantyEnd;
  final warranty = [
    if (warrantyEnd != null) (strings.mainWarranty, until(warrantyEnd)),
    for (final c in item.coverages)
      switch (c.kind) {
        CoverageKind.extendedWarranty => (
          _named(c, strings.extendedWarranty),
          fillTemplate(strings.range, {
            'start': date(c.start),
            'end': date(c.end),
          }),
        ),
        CoverageKind.returnWindow => (
          _named(c, strings.returnWindow),
          until(c.end),
        ),
      },
  ];
  return ClaimPackContent(
    title: strings.title,
    headerLines: [
      fillTemplate(strings.generated, {'date': date(options.today)}),
      if (owner.isNotEmpty) fillTemplate(strings.owner, {'name': owner}),
    ],
    sections: [
      ClaimPackSection(
        strings.product,
        filled([
          (strings.itemName, item.name),
          (strings.brand, item.brand),
          (strings.model, item.model),
          (strings.serial, item.serial),
          (
            strings.purchased,
            item.purchaseDate == null ? null : date(item.purchaseDate!),
          ),
          (strings.retailer, item.retailer),
          (strings.invoiceNo, item.invoiceNo),
        ]),
      ),
      if (warranty.isNotEmpty) ClaimPackSection(strings.warranty, warranty),
      ClaimPackSection(
        strings.fault,
        filled([
          // A draft's date is the day it was started, not a day it was sent.
          (
            strings.dateSent,
            claim.status == ClaimStatus.draft ? null : date(claim.date),
          ),
          (strings.reference, claim.reference),
        ]),
        text: claim.description,
      ),
    ],
    photosHeading: strings.faultPhotos,
    faultPhotos: images.faultPhotos,
    documents: [
      for (final pages in images.receipts)
        ClaimPackDocument(strings.receipt, pages),
      for (final pages in images.warrantyCards)
        ClaimPackDocument(strings.warrantyCard, pages),
    ],
    skippedTemplate: strings.skippedImages,
    pageTemplate: strings.page,
    skippedBefore: images.skipped,
  );
}

String _named(Coverage c, String fallback) {
  final label = c.label?.trim() ?? '';
  return label.isEmpty ? fallback : label;
}

/// Makes the claim file of one claim, and hands it to the share sheet or the
/// system's save picker (design section 6.16).
class ClaimPackExporter {
  ClaimPackExporter({
    required this.exportsDir,
    required this.assets,
    required this.loadFonts,
    required this.rasterizer,
    required this.share,
    required this.saver,
  });

  final Directory exportsDir;
  final ClaimPackAssets assets;
  final Future<ReportFonts> Function(List<FontPack> cjk) loadFonts;
  final PdfRasterizer rasterizer;
  final FileSharer share;
  final BackupSaver saver;

  Future<Result<ClaimPack>> build(
    Item item,
    Claim claim,
    ClaimPackOptions options,
    ClaimPackStrings strings, {
    double previewDpi = 110,
  }) async {
    try {
      final images = await assets.load(claim);
      final content = claimPackContentOf(item, claim, images, options, strings);
      final fonts = await loadFonts(options.cjkFonts);
      final made = await Isolate.run(() => assembleClaimPack(content, fonts));
      Uint8List? preview;
      try {
        preview = await rasterizer.firstPage(made.pdf, dpi: previewDpi);
      } on Object {
        // The file is fine; only its picture is missing.
      }
      final day = options.today;
      return Ok(
        ClaimPack(
          pdf: made.pdf,
          preview: preview,
          fileName:
              'SmartWarranty-claim-${day.year}${_two(day.month)}'
              '${_two(day.day)}.pdf',
          skippedImages: made.skipped,
          faultPhotos: images.faultPhotos.length,
          receipts: images.receipts.length,
          warrantyCards: images.warrantyCards.length,
          hasSerial: item.serial?.trim().isNotEmpty ?? false,
        ),
      );
    } on Object catch (e) {
      return Err(UnknownFailure(e.toString()));
    }
  }

  /// Opens the share sheet with the file.
  Future<Result<void>> shareFile(ClaimPack pack) =>
      _withFile(pack, (file) async {
        await share(file, name: pack.fileName, mimeType: 'application/pdf');
        return const Ok(null);
      });

  /// Lets the user pick where to keep the file. False when they backed out.
  Future<Result<bool>> saveFile(ClaimPack pack) => _withFile(
    pack,
    (file) async => switch (await saver.save(file, pack.fileName)) {
      Ok(:final value) => Ok(value != null),
      Err(:final failure) => Err(failure),
    },
  );

  /// The file only lives in the app's cache for as long as [use] needs it.
  Future<Result<T>> _withFile<T>(
    ClaimPack pack,
    Future<Result<T>> Function(File file) use,
  ) async {
    final file = File(p.join(exportsDir.path, pack.fileName));
    try {
      await exportsDir.create(recursive: true);
      await file.writeAsBytes(pack.pdf, flush: true);
      return await use(file);
    } on Object catch (e) {
      return Err(
        isOutOfSpace(e)
            ? StorageFullFailure(e.toString())
            : UnknownFailure(e.toString()),
      );
    } finally {
      try {
        if (await file.exists()) await file.delete();
      } on FileSystemException {
        // The folder is emptied on the next start.
      }
    }
  }

  static String _two(int n) => n.toString().padLeft(2, '0');
}
