import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import '../../../core/files/attachment_processor.dart';
import '../../../core/files/pdf_rasterizer.dart';
import '../../attachments/domain/attachment_picker.dart';
import '../domain/ocr_script.dart';
import '../domain/parsed_receipt.dart';
import '../domain/receipt_parser.dart';

abstract interface class OcrGateway {
  /// Text lines in reading order. Throws when recognition fails.
  Future<List<String>> recognize(Uint8List image, OcrScript script);
}

typedef ParseRunner = Future<ParsedReceipt> Function(ParsedReceipt Function());

typedef _Parse = ParsedReceipt Function(
  ReceiptParser parser,
  List<String> lines,
  String rulesLocale,
);

const _pdfOcrDpi = 200.0;

/// Never throws: a failed, empty or slow read is an empty [ParsedReceipt], so
/// the caller has one "nothing found" path.
class OcrService {
  OcrService({
    required this.gateway,
    required this.rasterizer,
    required this.parser,
    this.timeout = const Duration(seconds: 10),
    this.runParse = Isolate.run,
  });

  final OcrGateway gateway;
  final PdfRasterizer rasterizer;
  final ReceiptParser parser;
  final Duration timeout;
  final ParseRunner runParse;

  Future<ParsedReceipt> read(
    PickedInput input, {
    required String locale,
    required String fallbackCurrency,
    required DateTime today,
  }) => _guarded(
    input,
    locale,
    (parser, lines, rulesLocale) => parser.parse(
      lines: lines,
      locale: rulesLocale,
      today: today,
      fallbackCurrency: fallbackCurrency,
    ),
  );

  /// Reads the rating plate of a device instead of a receipt.
  Future<ParsedReceipt> readLabel(
    PickedInput input, {
    required String locale,
  }) => _guarded(
    input,
    locale,
    (parser, lines, rulesLocale) =>
        parser.parseLabel(lines: lines, locale: rulesLocale),
  );

  Future<ParsedReceipt> _guarded(
    PickedInput input,
    String locale,
    _Parse parse,
  ) async {
    try {
      return await _read(input, locale, parse).timeout(timeout);
    } catch (_) {
      return const ParsedReceipt();
    }
  }

  Future<ParsedReceipt> _read(
    PickedInput input,
    String locale,
    _Parse parseLines,
  ) async {
    final image = isPdf(input.bytes)
        ? await rasterizer.firstPage(input.bytes, dpi: _pdfOcrDpi)
        : input.bytes;
    if (image == null) return const ParsedReceipt();
    if ((imagePixels(image) ?? 0) > maxImagePixels) {
      return const ParsedReceipt();
    }

    // Off the UI isolate: a long receipt parses synchronously, and the
    // `timeout` above cannot interrupt that.
    final parser = this.parser;
    Future<ParsedReceipt> parse(List<String> lines, String rulesLocale) =>
        runParse(() => parseLines(parser, lines, rulesLocale));

    final script = ocrScriptFor(locale);
    final lines = await gateway.recognize(image, script);
    final first = await parse(lines, locale);
    if (!first.isEmpty || (script == OcrScript.latin && locale == 'en')) {
      return first;
    }
    // Same image, same recognizer: only the rules differ, so reuse the lines.
    final latin = script == OcrScript.latin
        ? lines
        : await gateway.recognize(image, OcrScript.latin);
    return await parse(latin, 'en');
  }
}
