import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/reports/data/pdf_font_store.dart';
import 'package:smart_warranty/features/reports/domain/cjk_fonts.dart';

void main() {
  final real = File('web/IntroductionPage/fonts/v1/${FontPack.jp.file}')
      .readAsBytesSync();
  late HttpServer server;
  late Directory tmp;
  late Uint8List served;
  var status = HttpStatus.ok;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('fonts_test');
    served = real;
    status = HttpStatus.ok;
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((req) async {
      final ok = req.uri.path == '/${FontPack.jp.path}';
      req.response.statusCode = ok ? status : HttpStatus.notFound;
      if (ok && status == HttpStatus.ok) req.response.add(served);
      await req.response.close();
    });
  });
  tearDown(() async {
    await server.close(force: true);
    await tmp.delete(recursive: true);
  });

  PdfFontStore store({String? base}) => PdfFontStore(
    base: base ?? 'http://127.0.0.1:${server.port}/',
    dir: () async => tmp,
  );

  test('a downloaded font is kept and read back', () async {
    final s = store();
    expect(await s.has(FontPack.jp), isFalse);
    final seen = <int>[];
    final result = await s.download(FontPack.jp, onProgress: seen.add);
    expect(result, isA<Ok<void>>());
    expect(seen.last, FontPack.jp.bytes);
    expect(await s.has(FontPack.jp), isTrue);
    expect(await store().read(FontPack.jp), real);
  });

  test('a file whose hash does not match is thrown away', () async {
    served = Uint8List.fromList(real)..[1000] ^= 0xFF;
    final s = store();
    expect(await s.download(FontPack.jp), isA<Err<void>>());
    expect(await s.has(FontPack.jp), isFalse);
    expect(await s.read(FontPack.jp), isNull);
    expect(tmp.listSync(recursive: true).whereType<File>(), isEmpty);
  });

  test('a file of the wrong size is thrown away', () async {
    served = Uint8List.sublistView(real, 0, 1000);
    final s = store();
    expect(await s.download(FontPack.jp), isA<Err<void>>());
    expect(tmp.listSync(recursive: true).whereType<File>(), isEmpty);
  });

  test('cancelling stops the transfer and keeps nothing', () async {
    final cancel = Completer<void>();
    final result = await store().download(
      FontPack.jp,
      cancel: cancel.future,
      onProgress: (_) {
        if (!cancel.isCompleted) cancel.complete();
      },
    );
    expect(result, isA<Err<void>>());
    expect(tmp.listSync(recursive: true).whereType<File>(), isEmpty);
  });

  test('a store that cannot reach its folder fails without throwing', () async {
    final s = PdfFontStore(
      base: 'http://127.0.0.1:${server.port}/',
      dir: () async => throw const FileSystemException('no folder'),
    );
    expect(await s.download(FontPack.jp), isA<Err<void>>());
  });

  test('an HTTP error or an unset CDN fails without a file', () async {
    expect(store(base: '').canDownload, isFalse);
    expect(store().canDownload, isTrue);
    status = HttpStatus.serviceUnavailable;
    expect(await store().download(FontPack.jp), isA<Err<void>>());
    expect(await store(base: '').download(FontPack.jp), isA<Err<void>>());
    expect(await store().download(FontPack.kr), isA<Err<void>>());
    expect(tmp.listSync(recursive: true).whereType<File>(), isEmpty);
  });
}
