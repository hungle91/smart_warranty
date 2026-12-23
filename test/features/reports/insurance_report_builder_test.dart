import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:intl/date_symbol_data_local.dart';
import 'package:smart_warranty/core/files/device_storage.dart';
import 'package:smart_warranty/core/files/pdf_rasterizer.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/items/domain/coverage.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';
import 'package:smart_warranty/features/reports/application/insurance_report_builder.dart';
import 'package:smart_warranty/features/reports/domain/cjk_fonts.dart';
import 'package:smart_warranty/features/reports/domain/insurance_report.dart';

import '../../support/pdf_text.dart';

const _strings = ReportStrings(
  title: 'Insurance report',
  generated: 'Generated {date}',
  owner: 'Owner: {name}',
  summaryItems: 'Items: {count}',
  summaryActive: 'Under warranty: {count}',
  summaryValue: 'Total value: {amount}',
  columnItem: 'Item',
  columnBrandModel: 'Brand / model',
  columnSerial: 'Serial',
  columnPurchased: 'Purchased',
  columnPrice: 'Price',
  columnStatus: 'Warranty',
  statusActive: 'Active',
  statusExpiringSoon: 'Expiring soon',
  statusExpired: 'Expired',
  statusNone: 'No warranty',
  extendedWarranty: 'Extended cover',
  appendix: 'Appendix',
  receiptOf: 'Receipt: {name}',
  skippedImages: '{count} images skipped',
  footer: 'Prices as recorded by the owner',
  page: 'Page {page} / {total}',
);

class _Assets implements ReportAssets {
  _Assets({this.bad = const {}, this.gate});

  final Set<String> bad;
  Completer<void>? gate;
  var loads = 0;

  static final jpg = Uint8List.fromList(
    img.encodeJpg(img.Image(width: 80, height: 60)),
  );

  @override
  Future<ReportImages> load(
    Item item, {
    required bool photo,
    required bool receipts,
  }) async {
    loads++;
    if (loads == 3) await gate?.future;
    final broken = bad.contains(item.name);
    return ReportImages(
      photo: photo ? (broken ? Uint8List.fromList([1, 2, 3]) : jpg) : null,
      receipts: receipts ? [jpg] : const [],
    );
  }
}

class _Storage implements DeviceStorage {
  _Storage([this.free]);

  final int? free;

  @override
  Future<int?> freeBytes(String path) async => free;

  @override
  Future<void> syncDirectory(String path) async {}
}

class _Rasterizer implements PdfRasterizer {
  Uint8List? seen;

  @override
  Future<Uint8List?> firstPage(Uint8List pdf, {double dpi = 72}) async {
    seen = pdf;
    return Uint8List.fromList([9]);
  }

  @override
  Stream<PdfPageImage> pages(Uint8List pdf, {required int limit}) =>
      const Stream.empty();

  @override
  Future<PdfPageImage?> page(Uint8List pdf, {required int index}) async => null;
}

Item _item(int i, {String? serial}) => Item(
  id: 'id$i',
  name: 'Item $i',
  brand: 'Brand',
  model: 'M$i',
  serial: serial,
  purchaseDate: DateTime.utc(2025, 1, 1),
  price: Money(100000 * (i + 1), 'VND'),
  warranty: WarrantyUntil(DateTime.utc(2027, 1, 1)),
);

final _options = ReportOptions(today: DateTime.utc(2026, 6, 15), locale: 'en');

void main() {
  late Directory tmp;
  late Directory exports;
  late _Rasterizer rasterizer;

  setUpAll(initializeDateFormatting);

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('report_test');
    exports = Directory('${tmp.path}/exports');
    rasterizer = _Rasterizer();
  });
  tearDown(() => tmp.delete(recursive: true));

  Future<ReportFonts> fonts(List<FontPack> cjk) async => ReportFonts(
    regular: File('assets/fonts/BeVietnamPro-Regular.ttf').readAsBytesSync(),
    bold: File('assets/fonts/BeVietnamPro-Bold.ttf').readAsBytesSync(),
  );

  InsuranceReportBuilder builder({_Assets? assets, DeviceStorage? storage}) =>
      InsuranceReportBuilder(
        exportsDir: exports,
        assets: assets ?? _Assets(),
        loadFonts: fonts,
        storage: storage ?? _Storage(),
        rasterizer: rasterizer,
        clock: () => DateTime.utc(2026, 6, 15, 10),
      );

  Future<List<ReportEvent>> run(
    InsuranceReportBuilder b,
    List<Item> items,
    ReportOptions options,
  ) => b.start(items, options, _strings).events.toList();

  Future<Uint8List> pdfOf(List<ReportEvent> events) async {
    final done = events.last as ReportDone;
    return File(done.path).readAsBytes();
  }

  test('30 items give an openable PDF with a sensible page count', () async {
    final events = await run(builder(), [
      for (var i = 0; i < 30; i++) _item(i),
    ], _options);
    final progress = events.whereType<ReportProgress>().toList();
    expect(progress.length, 30);
    expect(progress.last.done, 30);
    final pdf = await pdfOf(events);
    expect(String.fromCharCodes(pdf.sublist(0, 5)), '%PDF-');
    expect(pdfPageCount(pdf), inInclusiveRange(2, 3));
    final text = extractPdfText(pdf);
    expect(text, contains('Insurance report'));
    expect(text, contains('Items: 30'));
    expect(text, contains('Prices as recorded by the owner'));
  });

  test('masked serial never appears in full, plain serial does', () async {
    final items = [_item(1, serial: 'SN-ABCDEFGH-4321')];
    final masked = await pdfOf(
      await run(
        builder(),
        items,
        ReportOptions(today: _options.today, locale: 'en', maskSerial: true),
      ),
    );
    final maskedText = extractPdfText(masked);
    expect(maskedText, isNot(contains('ABCDEFGH')));
    expect(maskedText, isNot(contains('ABCDEFGH')));
    expect(maskedText, contains('4321'));

    final plain = await pdfOf(await run(builder(), items, _options));
    expect(extractPdfText(plain), contains('ABCDEFGH'));
  });

  test('an extended warranty moves the status and is named', () async {
    final expired = _item(1)
        .copyWith(warranty: WarrantyUntil(DateTime.utc(2026, 1, 1)));
    final covered = expired.copyWith(
      coverages: [
        Coverage(
          id: 'c',
          kind: CoverageKind.extendedWarranty,
          start: DateTime.utc(2026, 1, 2),
          end: DateTime.utc(2028, 3, 9),
        ),
      ],
    );
    final plain = extractPdfText(
      await pdfOf(await run(builder(), [expired], _options)),
    );
    expect(plain, contains('Expired'));
    expect(plain, isNot(contains('Extended cover')));

    final text = extractPdfText(
      await pdfOf(await run(builder(), [covered], _options)),
    );
    expect(text, contains('Active'));
    expect(text, contains('3/9/2028'));
    expect(text, contains('Extended cover: 1/2/2026'));
    expect(text, contains('3/9/2028'));
    expect(text, contains('Under warranty: 1'));
  });

  test('a broken image is dropped, counted and noted in the PDF', () async {
    final events = await run(builder(assets: _Assets(bad: {'Item 1'})), [
      for (var i = 0; i < 3; i++) _item(i),
    ], ReportOptions(today: _options.today, locale: 'en', includePhotos: true));
    final done = events.last as ReportDone;
    expect(done.skippedImages, 1);
    expect(
      extractPdfText(await File(done.path).readAsBytes()),
      contains('1 images skipped'),
    );
  });

  test('receipts go to the appendix', () async {
    final pdf = await pdfOf(
      await run(
        builder(),
        [_item(1)],
        ReportOptions(
          today: _options.today,
          locale: 'en',
          includeReceipts: true,
        ),
      ),
    );
    final text = extractPdfText(pdf);
    expect(text, contains('Appendix'));
    expect(text, contains('Receipt: Item 1'));
  });

  test('cancelling halfway leaves nothing in exports', () async {
    final gate = Completer<void>();
    final job = builder(assets: _Assets(gate: gate))
        .start([for (var i = 0; i < 6; i++) _item(i)], _options, _strings);
    final seen = <ReportEvent>[];
    final closed = Completer<void>();
    job.events.listen(seen.add, onDone: closed.complete);
    while (seen.whereType<ReportProgress>().length < 2) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    await job.cancel();
    gate.complete();
    await closed.future;
    expect(seen.whereType<ReportDone>(), isEmpty);
    expect(exports.listSync(), isEmpty);
  });

  test('cancel returns even when nobody listens to the events', () async {
    final job = builder().start([_item(1)], _options, _strings);
    await job.cancel().timeout(const Duration(seconds: 5));
    expect(exports.existsSync() ? exports.listSync() : const [], isEmpty);
  });

  test('cancelling before the worker is up leaves nothing behind', () async {
    final job = builder().start(
      [for (var i = 0; i < 3; i++) _item(i)],
      _options,
      _strings,
    );
    final events = job.events.toList();
    await job.cancel();
    expect((await events).whereType<ReportDone>(), isEmpty);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(exports.existsSync() ? exports.listSync() : const [], isEmpty);
  });

  test('too little free space reports storageFull', () async {
    final events = await run(builder(storage: _Storage(1024)), [
      _item(1),
    ], _options);
    expect((events.single as ReportFailed).failure, isA<StorageFullFailure>());
  });

  test('no items is a validation failure, not an empty PDF', () async {
    final events = await run(builder(), const [], _options);
    expect((events.single as ReportFailed).failure, isA<ValidationFailure>());
    expect(exports.existsSync() ? exports.listSync() : const [], isEmpty);
  });

  test('first page preview keeps the summary of every item', () async {
    final png = await builder().renderFirstPage(
      [for (var i = 0; i < 30; i++) _item(i)],
      _options,
      _strings,
    );
    expect(png, isNotNull);
    final pdf = rasterizer.seen!;
    expect(pdfPageCount(pdf), 1);
    final text = extractPdfText(pdf);
    expect(text, contains('Items: 30'));
    expect(text, contains('Item 0'));
    expect(text, isNot(contains('Item 20')));
  });

  test('summary lists the primary currency first', () async {
    final usd = _item(1).copyWith(price: const Money(300000, 'USD'));
    final vnd = _item(2).copyWith(price: const Money(1000000000, 'VND'));
    await builder().renderFirstPage(
      [vnd, usd],
      ReportOptions(
        today: _options.today,
        locale: 'en',
        primaryCurrency: 'USD',
      ),
      _strings,
    );
    final text = extractPdfText(rasterizer.seen!);
    expect(
      text.indexOf('Total value: \$'),
      lessThan(text.indexOf('Total value: ') + 1),
    );
    expect(text, contains(r'Total value: $3,000.00 Total value: ₫'));
  });
}
