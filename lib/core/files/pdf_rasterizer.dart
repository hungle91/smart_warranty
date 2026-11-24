import 'dart:typed_data';

class PdfPageImage {
  const PdfPageImage({
    required this.png,
    required this.width,
    required this.height,
  });

  final Uint8List png;
  final int width;
  final int height;
}

abstract interface class PdfRasterizer {
  /// PNG of page 1, or null when the PDF cannot be rendered. The default dpi
  /// suits a thumbnail; text recognition needs more.
  Future<Uint8List?> firstPage(Uint8List pdf, {double dpi = 72});

  /// Pages in order, produced one at a time. Yields at most [limit] + 1
  /// pages, so a caller can tell that the document was cut short.
  Stream<PdfPageImage> pages(Uint8List pdf, {required int limit});

  /// One page again, for pages that were dropped to save memory.
  Future<PdfPageImage?> page(Uint8List pdf, {required int index});
}
