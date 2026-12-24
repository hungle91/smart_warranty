import 'dart:async';
import 'dart:typed_data';

import 'package:archive/archive.dart' show getCrc32;
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/files/pdf_rasterizer.dart';
import 'package:smart_warranty/features/attachments/domain/attachment.dart';
import 'package:smart_warranty/features/attachments/domain/attachment_picker.dart';
import 'package:smart_warranty/features/scan/application/ocr_service.dart';
import 'package:smart_warranty/features/scan/domain/ocr_script.dart';

import '../../../support/receipt_loader.dart';

class _Gateway implements OcrGateway {
  _Gateway(this.answer);

  final Future<List<String>> Function(Uint8List image, OcrScript script) answer;
  final scripts = <OcrScript>[];
  final images = <Uint8List>[];

  @override
  Future<List<String>> recognize(Uint8List image, OcrScript script) {
    scripts.add(script);
    images.add(image);
    return answer(image, script);
  }
}

class _Pdf implements PdfRasterizer {
  double? dpi;

  @override
  Future<Uint8List?> firstPage(Uint8List pdf, {double dpi = 72}) async {
    this.dpi = dpi;
    return Uint8List.fromList([9, 9]);
  }

  @override
  Stream<PdfPageImage> pages(Uint8List pdf, {required int limit}) =>
      throw UnimplementedError();

  @override
  Future<PdfPageImage?> page(Uint8List pdf, {required int index}) =>
      throw UnimplementedError();
}

const _receipt = ['Samsung', 'Ngày: 12/11/2026', 'Tổng cộng: 14.990.000 ₫'];

PickedInput _photo([List<int> bytes = const [1, 2]]) => PickedInput(
  name: 'r.jpg',
  bytes: Uint8List.fromList(bytes),
  source: AttachmentSource.camera,
);

List<int> _pngHeader(int w, int h) {
  List<int> be(int v) => [v >> 24, v >> 16 & 255, v >> 8 & 255, v & 255];
  List<int> chunk(String type, List<int> data) {
    final body = [...type.codeUnits, ...data];
    return [...be(data.length), ...body, ...be(getCrc32(body))];
  }

  return [
    0x89,
    0x50,
    0x4E,
    0x47,
    0x0D,
    0x0A,
    0x1A,
    0x0A,
    ...chunk('IHDR', [...be(w), ...be(h), 8, 2, 0, 0, 0]),
    ...chunk('IDAT', [0]),
    ...chunk('IEND', const []),
  ];
}

void main() {
  final parser = loadReceiptParser();
  final today = DateTime(2026, 11, 20);
  late _Pdf pdf;

  OcrService service(_Gateway gateway, {Duration? timeout}) => OcrService(
    gateway: gateway,
    rasterizer: pdf,
    parser: parser,
    timeout: timeout ?? const Duration(seconds: 10),
  );

  Future<List<String>> lines(Uint8List _, OcrScript _) async => _receipt;

  setUp(() => pdf = _Pdf());

  test(
    'reads with the recognizer of the app locale and parses with its rules',
    () async {
      final gateway = _Gateway(lines);
      final parsed = await service(gateway)
          .read(_photo(), locale: 'vi', fallbackCurrency: 'VND', today: today);
      expect(gateway.scripts, [OcrScript.latin]);
      expect(parsed.date?.value, DateTime(2026, 11, 12));
      expect(parsed.total?.value, 14990000);
    },
  );

  test('uses the script of a non-Latin locale', () async {
    final gateway = _Gateway(lines);
    await service(gateway)
        .read(_photo(), locale: 'ja', fallbackCurrency: 'JPY', today: today);
    expect(gateway.scripts.first, OcrScript.japanese);
  });

  test('an empty result is retried once with Latin and the en rules', () async {
    final gateway = _Gateway(
      (_, script) async => script == OcrScript.latin ? _receipt : const [],
    );
    final parsed = await service(gateway)
        .read(_photo(), locale: 'ko', fallbackCurrency: 'KRW', today: today);
    expect(gateway.scripts, [OcrScript.korean, OcrScript.latin]);
    expect(parsed.isEmpty, isFalse);
  });

  test(
    'a Latin locale retries with en rules without reading the image again',
    () async {
      final gateway = _Gateway((_, _) async => const []);
      final parsed = await service(gateway)
          .read(_photo(), locale: 'de', fallbackCurrency: 'EUR', today: today);
      expect(gateway.scripts, [OcrScript.latin]);
      expect(parsed.isEmpty, isTrue);
    },
  );

  test('a device label gives only its codes', () async {
    final gateway = _Gateway(
      (_, _) async => ['Samsung', 'S/N: 0B2X5DBR', 'Date: 12/11/2026'],
    );
    final parsed = await service(gateway).readLabel(_photo(), locale: 'vi');
    expect(parsed.serial?.value, '0B2X5DBR');
    expect(parsed.date, isNull);
  });

  test('a recognizer failure reads as nothing found', () async {
    final gateway = _Gateway((_, _) => throw StateError('mlkit'));
    final parsed = await service(gateway)
        .read(_photo(), locale: 'vi', fallbackCurrency: 'VND', today: today);
    expect(parsed.isEmpty, isTrue);
  });

  test('a read that outlasts the timeout reads as nothing found', () async {
    final gateway = _Gateway((_, _) => Completer<List<String>>().future);
    final parsed = await service(
      gateway,
      timeout: const Duration(milliseconds: 10),
    ).read(_photo(), locale: 'vi', fallbackCurrency: 'VND', today: today);
    expect(parsed.isEmpty, isTrue);
  });

  test(
    'a PDF is rendered at reading resolution and its page is read',
    () async {
      final gateway = _Gateway(lines);
      final input = PickedInput(
        name: 'r.pdf',
        bytes: Uint8List.fromList('%PDF-1.4'.codeUnits),
        source: AttachmentSource.file,
      );
      await service(gateway)
          .read(input, locale: 'vi', fallbackCurrency: 'VND', today: today);
      expect(pdf.dpi, greaterThan(72));
      expect(gateway.images.single, [9, 9]);
    },
  );

  test('an image over the pixel limit is not sent to the recognizer', () async {
    final gateway = _Gateway(lines);
    final parsed = await service(gateway).read(
      _photo(_pngHeader(12000, 9000)),
      locale: 'vi',
      fallbackCurrency: 'VND',
      today: today,
    );
    expect(parsed.isEmpty, isTrue);
    expect(gateway.scripts, isEmpty);
  });

  test('a PDF that cannot be rendered reads as nothing found', () async {
    final gateway = _Gateway(lines);
    final parsed =
        await OcrService(
          gateway: gateway,
          rasterizer: _NoPage(),
          parser: parser,
        ).read(
          PickedInput(
            name: 'r.pdf',
            bytes: Uint8List.fromList('%PDF-1.4'.codeUnits),
            source: AttachmentSource.file,
          ),
          locale: 'vi',
          fallbackCurrency: 'VND',
          today: today,
        );
    expect(parsed.isEmpty, isTrue);
    expect(gateway.scripts, isEmpty);
  });
}

class _NoPage extends _Pdf {
  @override
  Future<Uint8List?> firstPage(Uint8List pdf, {double dpi = 72}) async => null;
}
