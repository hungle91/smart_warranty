import 'dart:typed_data';

import '../../../core/files/pdf_rasterizer.dart';
import '../../../core/utils/result.dart';
import '../../attachments/application/attachment_use_cases.dart';
import '../../attachments/domain/attachment.dart';
import '../../attachments/domain/attachment_repository.dart';
import '../../items/domain/item.dart';
import '../domain/insurance_report.dart';

/// Reads an item's first photo and its receipts through [OpenAttachment].
/// PDF receipts are drawn as their first page. Anything that cannot be read
/// is counted, not thrown.
class AttachmentReportAssets implements ReportAssets {
  const AttachmentReportAssets({
    required this.repository,
    required this.open,
    required this.rasterizer,
  });

  static const _pdfDpi = 110.0;

  final AttachmentRepository repository;
  final OpenAttachment open;
  final PdfRasterizer rasterizer;

  @override
  Future<ReportImages> load(
    Item item, {
    required bool photo,
    required bool receipts,
  }) async {
    final all = await repository.watchByItem(item.id).first;
    var skipped = 0;

    Future<Uint8List?> bytesOf(Attachment a) async {
      final bytes = await _bytes(a);
      if (bytes == null) skipped++;
      return bytes;
    }

    Uint8List? first;
    if (photo) {
      final a = all.where((a) => a.kind == AttachmentKind.photo).firstOrNull;
      if (a != null) first = await bytesOf(a);
    }
    final found = <Uint8List>[];
    if (receipts) {
      for (final a in all.where((a) => a.kind == AttachmentKind.receipt)) {
        final bytes = await bytesOf(a);
        if (bytes != null) found.add(bytes);
      }
    }
    return ReportImages(photo: first, receipts: found, skipped: skipped);
  }

  Future<Uint8List?> _bytes(Attachment a) async {
    final opened = await open(a.id);
    if (opened is! Ok<AttachmentContent>) return null;
    final bytes = switch (opened.value) {
      InMemoryContent(:final bytes) => bytes,
    };
    try {
      return a.isPdf ? await rasterizer.firstPage(bytes, dpi: _pdfDpi) : bytes;
    } on Object {
      return null;
    }
  }
}
