import 'package:flutter/services.dart';
import 'package:printing/printing.dart';

import 'pdf_rasterizer.dart';

class PrintingPdfRasterizer implements PdfRasterizer {
  const PrintingPdfRasterizer();

  static const _viewerDpi = 144.0;

  /// Method `pageCount`: takes the bytes of a PDF, returns its number of pages
  /// as an int, or an error when it cannot be opened.
  static const _channel = MethodChannel('com.xocami.smart_warranty/pdf');

  static Future<void> _pending = Future.value();

  /// Runs [job] after every earlier one. A native raster cannot be cancelled
  /// and holds several copies of the whole PDF, so jobs must not overlap.
  static Future<T> _queued<T>(Future<T> Function() job) {
    final result = _pending.then((_) => job());
    _pending = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  /// Always one page per call: without `pages` the platform renders the whole
  /// document and buffers every page, whether or not anyone reads them.
  static Future<PdfRaster?> _raster(
    Uint8List pdf,
    int index,
    double dpi,
  ) async {
    await for (final page in Printing.raster(pdf, pages: [index], dpi: dpi)) {
      return page;
    }
    return null;
  }

  /// Null when the platform cannot tell; [pages] then reads until a page fails.
  static Future<int?> _pageCount(Uint8List pdf) async {
    try {
      return await _channel.invokeMethod<int>('pageCount', pdf);
    } on Object {
      return null;
    }
  }

  @override
  Future<Uint8List?> firstPage(Uint8List pdf, {double dpi = 72}) =>
      _queued(() async => await (await _raster(pdf, 0, dpi))?.toPng());

  @override
  Future<PdfPageImage?> page(Uint8List pdf, {required int index}) =>
      _queued(() async {
        try {
          final page = await _raster(pdf, index, _viewerDpi);
          if (page == null) return null;
          return PdfPageImage(
            png: await page.toPng(),
            width: page.width,
            height: page.height,
          );
        } catch (_) {
          // The platform reports a page past the end of the document as an
          // error, the same way as a page it cannot render.
          return null;
        }
      });

  @override
  Stream<PdfPageImage> pages(Uint8List pdf, {required int limit}) async* {
    // Android logs a page past the end as a fatal exception and leaks the open
    // document, so stop at the last page when the count is known.
    final count = await _queued(() => _pageCount(pdf));
    for (var i = 0; i <= limit; i++) {
      final image = await page(pdf, index: i);
      if (image == null) {
        if (i == 0) throw StateError('PDF has no readable page');
        return;
      }
      yield image;
      if (i + 1 == count) return;
    }
  }
}
