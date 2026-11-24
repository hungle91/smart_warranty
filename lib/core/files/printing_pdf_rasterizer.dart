import 'dart:typed_data';

import 'package:printing/printing.dart';

import 'pdf_rasterizer.dart';

class PrintingPdfRasterizer implements PdfRasterizer {
  const PrintingPdfRasterizer();

  static const _viewerDpi = 144.0;

  @override
  Future<Uint8List?> firstPage(Uint8List pdf, {double dpi = 72}) async {
    await for (final page in Printing.raster(pdf, pages: [0], dpi: dpi)) {
      return page.toPng();
    }
    return null;
  }

  @override
  Future<PdfPageImage?> page(Uint8List pdf, {required int index}) async {
    await for (final page in Printing.raster(
      pdf,
      pages: [index],
      dpi: _viewerDpi,
    )) {
      return PdfPageImage(
        png: await page.toPng(),
        width: page.width,
        height: page.height,
      );
    }
    return null;
  }

  @override
  Stream<PdfPageImage> pages(Uint8List pdf, {required int limit}) async* {
    var count = 0;
    await for (final page in Printing.raster(pdf, dpi: _viewerDpi)) {
      yield PdfPageImage(
        png: await page.toPng(),
        width: page.width,
        height: page.height,
      );
      if (++count > limit) return;
    }
  }
}
