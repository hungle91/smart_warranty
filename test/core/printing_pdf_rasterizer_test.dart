import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/files/printing_pdf_rasterizer.dart';

const _channel = MethodChannel('net.nfet.printing');
const _pdfChannel = MethodChannel('com.xocami.smart_warranty/pdf');

/// Stands in for the Android side of `printing`: it renders every page it is
/// asked for, cannot be paused or cancelled, and fails a page index outside
/// the document.
class _FakeNative {
  _FakeNative(this.pageCount);

  final int pageCount;
  final requests = <List<int>?>[];
  var _running = 0;
  var maxRunning = 0;

  Future<Object?> handle(MethodCall call) async {
    if (call.method != 'rasterPdf') return null;
    final args = call.arguments as Map;
    final pages = (args['pages'] as List?)?.cast<int>();
    requests.add(pages);
    unawaited(
      _render(args['job'] as int, pages ?? List.generate(pageCount, (i) => i)),
    );
    return null;
  }

  Future<void> _render(int job, List<int> pages) async {
    maxRunning = max(maxRunning, ++_running);
    String? error;
    for (final index in pages) {
      await Future<void>.delayed(const Duration(milliseconds: 2));
      if (index >= pageCount) {
        error = 'Invalid page index';
        break;
      }
      await _send('onPageRasterized', {
        'image': Uint8List(16),
        'width': 2,
        'height': 2,
        'job': job,
      });
    }
    _running--;
    await _send('onPageRasterEnd', {'job': job, 'error': error});
  }

  Future<void> _send(String method, Map<String, Object?> args) =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
            _channel.name,
            _channel.codec.encodeMethodCall(MethodCall(method, args)),
            (_) {},
          );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const rasterizer = PrintingPdfRasterizer();
  final pdf = Uint8List(8);

  _FakeNative native(int pageCount) {
    final fake = _FakeNative(pageCount);
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_channel, fake.handle);
    addTearDown(() => messenger.setMockMethodCallHandler(_channel, null));
    return fake;
  }

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 200));

  test('a paused reader stops native work after the page in flight', () async {
    final fake = native(40);
    final sub = rasterizer.pages(pdf, limit: 100).listen(null);
    sub.onData((_) => sub.pause());
    await settle();

    expect(fake.requests, everyElement(hasLength(1)));
    expect(fake.requests.length, lessThanOrEqualTo(2));
    await sub.cancel();
  });

  test('a document that ends before the limit yields all its pages', () async {
    final fake = native(3);
    final pages = await rasterizer.pages(pdf, limit: 100).toList();

    expect(pages, hasLength(3));
    expect(pages.first.width, 2);
    expect(pages.first.png, isNotEmpty);
    expect(fake.requests, [
      [0],
      [1],
      [2],
      [3],
    ]);
  });

  void platformCounts(Future<Object?> Function(MethodCall) handler) {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_pdfChannel, handler);
    addTearDown(() => messenger.setMockMethodCallHandler(_pdfChannel, null));
  }

  test('a known page count stops before a page past the end', () async {
    final fake = native(3);
    final calls = <MethodCall>[];
    platformCounts((call) async {
      calls.add(call);
      return 3;
    });
    final pages = await rasterizer.pages(pdf, limit: 100).toList();

    expect(pages, hasLength(3));
    expect(fake.requests, [
      [0],
      [1],
      [2],
    ]);
    expect(calls.single.method, 'pageCount');
    expect(calls.single.arguments, pdf);
  });

  test('a known page count over the limit still shows the cut', () async {
    final fake = native(10);
    platformCounts((_) async => 10);
    expect(await rasterizer.pages(pdf, limit: 3).toList(), hasLength(4));
    expect(fake.requests, hasLength(4));
  });

  test('a page count that fails still yields all pages', () async {
    native(3);
    platformCounts((_) async => throw PlatformException(code: 'pdf'));
    expect(await rasterizer.pages(pdf, limit: 100).toList(), hasLength(3));
  });

  test('a longer document is cut one page after the limit', () async {
    final fake = native(10);
    final pages = await rasterizer.pages(pdf, limit: 3).toList();

    expect(pages, hasLength(4));
    expect(fake.requests, hasLength(4));
  });

  test('a document with no readable first page is an error', () async {
    native(0);
    await expectLater(
      rasterizer.pages(pdf, limit: 100).toList(),
      throwsA(anything),
    );
  });

  test('one page that cannot be rendered is null, not an error', () async {
    native(3);
    expect(await rasterizer.page(pdf, index: 1), isNotNull);
    expect(await rasterizer.page(pdf, index: 7), isNull);
  });

  test('closing the reader stops native work', () async {
    final fake = native(40);
    final sub = rasterizer.pages(pdf, limit: 100).listen(null);
    sub.onData((_) => sub.cancel());
    await settle();

    expect(fake.requests, everyElement(hasLength(1)));
    expect(fake.requests.length, lessThanOrEqualTo(2));
  });

  test('a job that fails does not hold up the next one', () async {
    native(0);
    await expectLater(rasterizer.firstPage(pdf), throwsA(anything));
    native(3);
    expect(await rasterizer.firstPage(pdf), isNotEmpty);
  });

  test('only one native job runs at a time', () async {
    final fake = native(40);
    final reading = rasterizer.pages(pdf, limit: 5).toList();
    await Future.wait([
      rasterizer.firstPage(pdf),
      rasterizer.page(pdf, index: 3),
      rasterizer.page(pdf, index: 4),
    ]);
    await reading;

    expect(fake.requests, hasLength(9));
    expect(fake.maxRunning, 1);
  });
}
