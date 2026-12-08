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

  /// Pages in order, each rendered only once the listener is ready for it.
  /// Yields at most [limit] + 1 pages, so a caller can tell that the document
  /// was cut short. Fails when not even the first page can be rendered.
  Stream<PdfPageImage> pages(Uint8List pdf, {required int limit});

  /// One page again, for pages that were dropped to save memory. Null when
  /// the page cannot be rendered.
  Future<PdfPageImage?> page(Uint8List pdf, {required int index});
}
