import 'dart:typed_data';

import 'package:printing/printing.dart';

import 'pdf_rasterizer.dart';

class PrintingPdfRasterizer implements PdfRasterizer {
  const PrintingPdfRasterizer();

  static const _viewerDpi = 144.0;

  @override
  Future<Uint8List?> firstPage(Uint8List pdf) async {
    await for (final page in Printing.raster(pdf, pages: [0], dpi: 72)) {
      return page.toPng();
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
