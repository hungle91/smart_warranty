import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../reports/data/report_assembler.dart' show shrinkImage;
import '../../reports/data/report_type.dart';
import '../../reports/domain/insurance_report.dart';
import '../domain/claim_pack.dart';

/// Lays a claim file out as a PDF. Runs in an isolate: decoding and resizing
/// the images is the slow part. Returns the bytes and how many images had to
/// be left out.
Future<({Uint8List pdf, int skipped})> assembleClaimPack(
  ClaimPackContent content,
  ReportFonts fonts, {
  bool compress = true,
}) async {
  var skipped = content.skippedBefore;
  List<pw.MemoryImage> images(List<Uint8List> all, int edge) {
    final out = <pw.MemoryImage>[];
    for (final bytes in all) {
      final shrunk = shrinkImage(bytes, edge: edge);
      shrunk == null ? skipped++ : out.add(pw.MemoryImage(shrunk));
    }
    return out;
  }

  final photos = images(content.faultPhotos, claimPackPhotoEdge);
  final documents = [
    for (final d in content.documents)
      (d.heading, images(d.pages, claimPackDocumentEdge)),
  ];

  final type = ReportType(fonts);
  final doc = pw.Document(theme: type.theme, compress: compress);
  final small = const pw.TextStyle(fontSize: 8);
  final body = const pw.TextStyle(fontSize: 10);
  final label = body.copyWith(color: PdfColors.grey700);
  final heading = type.bold.copyWith(fontSize: 13);

  pw.Widget section(String title) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 14, bottom: 4),
    child: type.text(title, heading),
  );

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      footer: (context) => pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(content.title, style: small),
          pw.Text(
            fillTemplate(content.pageTemplate, {
              'page': context.pageNumber,
              'total': context.pagesCount,
            }),
            style: small,
          ),
        ],
      ),
      build: (context) => [
        pw.Text(content.title, style: type.bold.copyWith(fontSize: 20)),
        pw.SizedBox(height: 4),
        for (final line in content.headerLines) type.text(line, body),
        if (skipped > 0) ...[
          pw.SizedBox(height: 6),
          pw.Text(
            fillTemplate(content.skippedTemplate, {'count': skipped}),
            style: small,
          ),
        ],
        for (final s in content.sections) ...[
          section(s.heading),
          if (s.rows.isNotEmpty)
            pw.Table(
              columnWidths: const {
                0: pw.FixedColumnWidth(130),
                1: pw.FlexColumnWidth(),
              },
              children: [
                for (final (name, value) in s.rows)
                  pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.symmetric(vertical: 2),
                        child: type.text(name, label),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.symmetric(vertical: 2),
                        child: type.text(value, body),
                      ),
                    ],
                  ),
              ],
            ),
          if (s.text.isNotEmpty)
            pw.Padding(
              padding: const pw.EdgeInsets.only(top: 4),
              child: type.text(s.text, body),
            ),
        ],
        if (photos.isNotEmpty) ...[
          section(content.photosHeading),
          // One row per pair, so the rows can break across pages.
          for (var i = 0; i < photos.length; i += 2)
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 8),
              child: pw.Row(
                children: [
                  for (var j = i; j < i + 2; j++)
                    pw.Expanded(
                      child: j < photos.length
                          ? pw.Padding(
                              padding: const pw.EdgeInsets.only(right: 8),
                              child: pw.Image(
                                photos[j],
                                height: 190,
                                fit: pw.BoxFit.contain,
                              ),
                            )
                          : pw.SizedBox(),
                    ),
                ],
              ),
            ),
        ],
        for (final (title, pages) in documents)
          for (final page in pages) ...[
            pw.NewPage(),
            type.text(title, heading),
            pw.SizedBox(height: 8),
            pw.Image(page, height: 700, fit: pw.BoxFit.contain),
          ],
      ],
    ),
  );
  return (pdf: await doc.save(), skipped: skipped);
}
