import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:smart_warranty/core/files/attachment_processor.dart';
import 'package:smart_warranty/core/files/pdf_rasterizer.dart';
import 'package:smart_warranty/core/utils/result.dart';

class _FakeRasterizer implements PdfRasterizer {
  _FakeRasterizer(this.png);
  final Uint8List? png;
  @override
  Future<Uint8List?> firstPage(Uint8List pdf, {double dpi = 72}) async => png;
  @override
  Future<PdfPageImage?> page(Uint8List pdf, {required int index}) async => null;
  @override
  Stream<PdfPageImage> pages(Uint8List pdf, {required int limit}) =>
      const Stream.empty();
}

class _ThrowingRasterizer implements PdfRasterizer {
  @override
  Future<Uint8List?> firstPage(Uint8List pdf, {double dpi = 72}) =>
      throw StateError('boom');
  @override
  Future<PdfPageImage?> page(Uint8List pdf, {required int index}) async => null;
  @override
  Stream<PdfPageImage> pages(Uint8List pdf, {required int limit}) =>
      const Stream.empty();
}

Uint8List jpg(int w, int h, {int? orientation}) {
  final image = img.Image(width: w, height: h);
  img.fill(image, color: img.ColorRgb8(200, 30, 30));
  if (orientation != null) image.exif.imageIfd.orientation = orientation;
  return img.encodeJpg(image);
}

Uint8List pdfBytes() => Uint8List.fromList('%PDF-1.4\n%fake\n'.codeUnits);

T ok<T>(Result<T> r) {
  expect(r, isA<Ok<T>>(), reason: r is Err<T> ? '${r.failure.message}' : null);
  return (r as Ok<T>).value;
}

AttachmentError error(Result<Object?> r) {
  expect(r, isA<Err<Object?>>());
  final f = (r as Err<Object?>).failure as ValidationFailure;
  return f.errors.single as AttachmentError;
}

void main() {
  final processor = AttachmentProcessor(_FakeRasterizer(null));

  group('images', () {
    test('rotates by EXIF orientation', () async {
      final out = ok(await processor.process(jpg(300, 200, orientation: 6)));
      final decoded = img.decodeJpg(out.bytes)!;
      expect((decoded.width, decoded.height), (200, 300));
      expect(out.mimeType, 'image/jpeg');
    });

    test('rotates a large image by EXIF after downsizing it', () async {
      final out = ok(await processor.process(jpg(2000, 1000, orientation: 6)));
      final decoded = img.decodeJpg(out.bytes)!;
      expect((decoded.width, decoded.height), (800, 1600));
    });

    test('downsizes long edge to 1600 and makes a 256 thumbnail', () async {
      final out = ok(await processor.process(jpg(3200, 1000)));
      final decoded = img.decodeJpg(out.bytes)!;
      expect((decoded.width, decoded.height), (1600, 500));
      final thumb = img.decodeJpg(out.thumbnail!)!;
      expect(thumb.width, 256);
      expect(thumb.height, lessThanOrEqualTo(256));
    });

    test('does not upscale a small image', () async {
      final out = ok(await processor.process(jpg(120, 80)));
      final decoded = img.decodeJpg(out.bytes)!;
      expect((decoded.width, decoded.height), (120, 80));
    });

    test('flattens PNG transparency onto white', () async {
      final png = img.encodePng(
        img.Image(width: 20, height: 20, numChannels: 4),
      );
      final out = ok(await processor.process(png));
      expect(out.mimeType, 'image/jpeg');
      final pixel = img.decodeJpg(out.bytes)!.getPixel(5, 5);
      expect(pixel.r, greaterThan(240));
      expect(pixel.g, greaterThan(240));
      expect(pixel.b, greaterThan(240));
    });

    test('strips EXIF from the output', () async {
      final input = jpg(100, 100, orientation: 1);
      final out = ok(await processor.process(input));
      expect(img.decodeJpg(out.bytes)!.exif.isEmpty, isTrue);
    });

    test('rejects corrupt image', () async {
      final bad = Uint8List.fromList([0xFF, 0xD8, 0xFF, ...List.filled(40, 1)]);
      expect(error(await processor.process(bad)), AttachmentError.corrupt);
    });

    test('rejects an image with too many pixels before decoding it', () async {
      final bad = img.encodePng(img.Image(width: 8, height: 8));
      final data = ByteData.sublistView(bad);
      data.setUint32(16, 12000);
      data.setUint32(20, 12000);
      expect(error(await processor.process(bad)), AttachmentError.corrupt);
    });
  });

  group('files', () {
    test('rejects unsupported type', () async {
      final junk = Uint8List.fromList(List.filled(64, 3));
      expect(
        error(await processor.process(junk)),
        AttachmentError.unsupportedType,
      );
    });

    test('rejects files over 25 MB', () async {
      final big = Uint8List(25 * 1024 * 1024 + 1);
      expect(error(await processor.process(big)), AttachmentError.tooLarge);
    });

    test('accepts a file of exactly 25 MB when valid', () async {
      final pdf = Uint8List(25 * 1024 * 1024)..setAll(0, pdfBytes());
      ok(await processor.process(pdf));
    });
  });

  group('pdf', () {
    test('keeps bytes and takes the thumbnail from the rasterizer', () async {
      final png = img.encodePng(img.Image(width: 600, height: 800));
      final p = AttachmentProcessor(_FakeRasterizer(png));
      final input = pdfBytes();
      final out = ok(await p.process(input));
      expect(out.bytes, input);
      expect(out.mimeType, 'application/pdf');
      final thumb = img.decodeJpg(out.thumbnail!)!;
      expect(thumb.height, 256);
    });

    test('keeps the file without a thumbnail when rasterizing fails', () async {
      for (final r in [_FakeRasterizer(null), _ThrowingRasterizer()]) {
        final out = ok(await AttachmentProcessor(r).process(pdfBytes()));
        expect(out.thumbnail, isNull);
      }
    });
  });
}
