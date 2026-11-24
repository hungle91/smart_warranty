import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../warranty/domain/warranty_status.dart';
import '../domain/insurance_report.dart';

const reportImageEdge = 512;

class _Prepared {
  _Prepared(this.row, this.photo, this.receipts);

  final ReportRow row;
  final pw.MemoryImage? photo;
  final List<pw.MemoryImage> receipts;
}

PdfColor _statusColor(WarrantyStatus s) => switch (s) {
  WarrantyStatus.active => const PdfColor.fromInt(0xFF1B7F3B),
  WarrantyStatus.expiringSoon => const PdfColor.fromInt(0xFFB45309),
  WarrantyStatus.expired => const PdfColor.fromInt(0xFFB3261E),
  WarrantyStatus.none => const PdfColor.fromInt(0xFF5F6368),
};

/// Shrinks to [reportImageEdge] and re-encodes; null when the bytes are not
/// an image.
Uint8List? shrinkImage(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return null;
  final longest = decoded.width > decoded.height
      ? decoded.width
      : decoded.height;
  final scaled = longest <= reportImageEdge
      ? decoded
      : img.copyResize(
          decoded,
          width: decoded.width >= decoded.height ? reportImageEdge : null,
          height: decoded.height > decoded.width ? reportImageEdge : null,
        );
  return img.encodeJpg(scaled, quality: 80);
}

/// Collects rows one at a time (so the caller can report progress) and lays
/// them out as a PDF at the end.
class ReportAssembler {
  ReportAssembler({
    required this.fonts,
    required this.strings,
    required this.headerLines,
    required this.summaryLines,
    required this.includePhotos,
    required this.includeReceipts,
    this.compress = true,
    this.appendix = true,
  });

  final ReportFonts fonts;
  final ReportStrings strings;
  final List<String> headerLines;
  final List<String> summaryLines;
  final bool includePhotos;
  final bool includeReceipts;
  final bool compress;
  final bool appendix;

  final _rows = <_Prepared>[];
  var skipped = 0;

  void add(ReportRow row) {
    skipped += row.skippedBefore;
    pw.MemoryImage? photo;
    if (includePhotos && row.photo != null) {
      final shrunk = shrinkImage(row.photo!);
      shrunk == null ? skipped++ : photo = pw.MemoryImage(shrunk);
    }
    final receipts = <pw.MemoryImage>[];
    if (includeReceipts) {
      for (final bytes in row.receipts) {
        final shrunk = shrinkImage(bytes);
        shrunk == null ? skipped++ : receipts.add(pw.MemoryImage(shrunk));
      }
    }
    _rows.add(_Prepared(row, photo, receipts));
  }

  Future<Uint8List> build() async {
    final theme = pw.ThemeData.withFont(
      base: pw.Font.ttf(ByteData.sublistView(fonts.regular)),
      bold: pw.Font.ttf(ByteData.sublistView(fonts.bold)),
    );
    final doc = pw.Document(theme: theme, compress: compress);
    final small = const pw.TextStyle(fontSize: 8);
    final bold = pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        footer: (context) => pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(strings.footer, style: small),
            pw.Text(
              fillTemplate(strings.page, {
                'page': context.pageNumber,
                'total': context.pagesCount,
              }),
              style: small,
            ),
          ],
        ),
        build: (context) => [
          pw.Text(
            strings.title,
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          for (final line in headerLines) pw.Text(line),
          pw.SizedBox(height: 10),
          for (final line in summaryLines)
            pw.Text(line, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          if (skipped > 0) ...[
            pw.SizedBox(height: 6),
            pw.Text(
              fillTemplate(strings.skippedImages, {'count': skipped}),
              style: small,
            ),
          ],
          pw.SizedBox(height: 12),
          _table(small, bold),
          if (appendix && _rows.any((r) => r.receipts.isNotEmpty)) ...[
            pw.SizedBox(height: 20),
            pw.Header(level: 1, text: strings.appendix),
            for (final r in _rows)
              for (final image in r.receipts)
                pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 12),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        fillTemplate(strings.receiptOf, {'name': r.row.name}),
                        style: bold,
                      ),
                      pw.SizedBox(height: 4),
                      pw.Image(image, height: 300, fit: pw.BoxFit.contain),
                    ],
                  ),
                ),
          ],
        ],
      ),
    );
    return doc.save();
  }

  pw.Widget _table(pw.TextStyle small, pw.TextStyle bold) {
    pw.Widget cell(pw.Widget child) =>
        pw.Padding(padding: const pw.EdgeInsets.all(3), child: child);
    pw.Widget text(String s, [pw.TextStyle? style]) =>
        cell(pw.Text(s, style: style ?? small));

    return pw.Table(
      border: const pw.TableBorder(
        horizontalInside: pw.BorderSide(color: PdfColors.grey400, width: 0.5),
        bottom: pw.BorderSide(color: PdfColors.grey400, width: 0.5),
      ),
      columnWidths: {
        0: includePhotos
            ? const pw.FixedColumnWidth(44)
            : const pw.FixedColumnWidth(0),
        1: const pw.FlexColumnWidth(3),
        2: const pw.FlexColumnWidth(2.5),
        3: const pw.FlexColumnWidth(2),
        4: const pw.FlexColumnWidth(2),
        5: const pw.FlexColumnWidth(2.5),
        6: const pw.FlexColumnWidth(2.5),
      },
      defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
      children: [
        pw.TableRow(
          repeat: true,
          decoration: const pw.BoxDecoration(color: PdfColors.grey200),
          children: [
            cell(pw.SizedBox()),
            text(strings.columnItem, bold),
            text(strings.columnBrandModel, bold),
            text(strings.columnSerial, bold),
            text(strings.columnPurchased, bold),
            text(strings.columnPrice, bold),
            text(strings.columnStatus, bold),
          ],
        ),
        for (final p in _rows)
          pw.TableRow(
            children: [
              cell(
                p.photo == null
                    ? pw.SizedBox()
                    : pw.Image(
                        p.photo!,
                        width: 36,
                        height: 36,
                        fit: pw.BoxFit.cover,
                      ),
              ),
              text(p.row.name),
              text(p.row.brandModel),
              text(p.row.serial),
              text(p.row.purchased),
              text(p.row.price),
              cell(
                pw.Row(
                  children: [
                    pw.Container(
                      width: 6,
                      height: 6,
                      margin: const pw.EdgeInsets.only(right: 3),
                      color: _statusColor(p.row.status),
                    ),
                    pw.Expanded(
                      child: pw.Text(
                        p.row.statusText,
                        style: small.copyWith(
                          color: _statusColor(p.row.status),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
      ],
    );
  }
}
