import 'dart:typed_data';

import 'package:printing/printing.dart';

import 'pdf_rasterizer.dart';

class PrintingPdfRasterizer implements PdfRasterizer {
  const PrintingPdfRasterizer();

  @override
  Future<Uint8List?> firstPage(Uint8List pdf) async {
    await for (final page in Printing.raster(pdf, pages: [0], dpi: 72)) {
      return page.toPng();
    }
    return null;
  }
}
