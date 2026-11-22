import 'dart:typed_data';

abstract interface class PdfRasterizer {
  /// PNG of page 1, or null when the PDF cannot be rendered.
  Future<Uint8List?> firstPage(Uint8List pdf);
}
