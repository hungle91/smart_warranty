import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:intl/date_symbol_data_local.dart';
import 'package:smart_warranty/core/files/pdf_rasterizer.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/backup/domain/backup.dart';
import 'package:smart_warranty/features/claim/application/claim_pack_exporter.dart';
import 'package:smart_warranty/features/claim/data/claim_pack_assets.dart';
import 'package:smart_warranty/features/claim/domain/claim_pack.dart';
import 'package:smart_warranty/features/items/domain/coverage.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/money.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';
import 'package:smart_warranty/features/reports/domain/cjk_fonts.dart';
import 'package:smart_warranty/features/reports/domain/insurance_report.dart';
import 'package:smart_warranty/features/service_history/domain/claim.dart';

import '../../support/pdf_text.dart';

const _strings = ClaimPackStrings(
  title: 'Warranty claim file',
  generated: 'Generated {date}',
  owner: 'Owner: {name}',
  product: 'Product details',
  itemName: 'Item name',
  brand: 'Brand',
  model: 'Model',
  serial: 'Serial number',
  purchased: 'Purchase date',
  retailer: 'Retailer',
  invoiceNo: 'Invoice number',
  warranty: 'Warranty',
  mainWarranty: 'Main warranty',
  extendedWarranty: 'Extended warranty',
  returnWindow: 'Return window',
  until: 'Until {date}',
  range: '{start} to {end}',
  fault: 'What is wrong',
  dateSent: 'Date sent',
  reference: 'Ticket number',
  faultPhotos: 'Fault photo',
  receipt: 'Receipt',
  warrantyCard: 'Warranty card',
  skippedImages: '{count} images skipped',
  page: 'Page {page} / {total}',
);

final _jpg = Uint8List.fromList(
  img.encodeJpg(img.Image(width: 80, height: 60)),
);

class _Assets implements ClaimPackAssets {
  _Assets(this.images);

  final ClaimPackImages images;

  @override
  Future<ClaimPackImages> load(Claim claim) async => images;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Rasterizer implements PdfRasterizer {
  var fail = false;

  @override
  Future<Uint8List?> firstPage(Uint8List pdf, {double dpi = 72}) async {
    if (fail) throw StateError('no renderer');
    return Uint8List.fromList([9]);
  }

  @override
  Stream<PdfPageImage> pages(Uint8List pdf, {required int limit}) =>
      const Stream.empty();

  @override
  Future<PdfPageImage?> page(Uint8List pdf, {required int index}) async => null;
}

class _Saver implements BackupSaver {
  /// Cannot cross to another isolate, like the database the real exporter
  /// reaches: building fails if the isolate closure ever captures the
  /// exporter.
  final port = ReceivePort();

  Result<String?> answer = const Ok('content://saved');
  final saved = <(String, int)>[];

  @override
  Future<Result<String?>> save(File file, String fileName) async {
    saved.add((fileName, await file.length()));
    return answer;
  }
}

final _item = Item(
  id: 'i1',
  name: 'Tivi Sony',
  brand: 'Sony',
  model: 'KD-55',
  serial: 'SN-ABCDEFGH-4321',
  purchaseDate: DateTime.utc(2025, 1, 14),
  price: const Money(15990000, 'VND'),
  retailer: 'Dien May Xanh',
  invoiceNo: 'INV-77',
  warranty: WarrantyUntil(DateTime.utc(2027, 1, 13)),
  coverages: [
    Coverage(
      id: 'e',
      kind: CoverageKind.extendedWarranty,
      label: 'Care Plus',
      start: DateTime.utc(2027, 1, 14),
      end: DateTime.utc(2028, 1, 13),
    ),
    Coverage(
      id: 'r',
      kind: CoverageKind.returnWindow,
      start: DateTime.utc(2025, 1, 14),
      end: DateTime.utc(2025, 1, 21),
    ),
  ],
);

Claim _claim({
  ClaimStatus status = ClaimStatus.submitted,
  String? reference = 'RMA-7',
}) => Claim(
  id: 'c1',
  itemId: 'i1',
  date: DateTime.utc(2026, 12, 20),
  status: status,
  description: 'Vertical lines on the screen',
  reference: reference,
  createdAt: DateTime.utc(2026, 12, 20),
  updatedAt: DateTime.utc(2026, 12, 20),
);

final _options = ClaimPackOptions(
  today: DateTime.utc(2026, 12, 24),
  locale: 'en',
  ownerName: ' An ',
);

void main() {
  late Directory tmp;
  late Directory exports;
  late _Rasterizer rasterizer;
  late _Saver saver;
  late List<(String, String, int)> shared;

  setUpAll(initializeDateFormatting);

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('claim_pack');
    exports = Directory('${tmp.path}/exports');
    rasterizer = _Rasterizer();
    saver = _Saver();
    shared = [];
  });
  tearDown(() {
    saver.port.close();
    return tmp.delete(recursive: true);
  });

  Future<ReportFonts> fonts(List<FontPack> cjk) async => ReportFonts(
    regular: File('assets/fonts/BeVietnamPro-Regular.ttf').readAsBytesSync(),
    bold: File('assets/fonts/BeVietnamPro-Bold.ttf').readAsBytesSync(),
  );

  ClaimPackExporter exporter([
    ClaimPackImages images = const ClaimPackImages(),
  ]) => ClaimPackExporter(
    exportsDir: exports,
    assets: _Assets(images),
    loadFonts: fonts,
    rasterizer: rasterizer,
    share: (file, {required name, required mimeType}) async =>
        shared.add((name, mimeType, await file.length())),
    saver: saver,
  );

  Future<ClaimPack> build(
    ClaimPackExporter e, {
    Claim? claim,
    Item? item,
  }) async => (await e.build(
    item ?? _item,
    claim ?? _claim(),
    _options,
    _strings,
  ) as Ok<ClaimPack>).value;

  group('content', () {
    ClaimPackContent content({Claim? claim, Item? item}) => claimPackContentOf(
      item ?? _item,
      claim ?? _claim(),
      const ClaimPackImages(),
      _options,
      _strings,
    );

    test('names the item with its full serial and leaves the price out', () {
      final c = content();
      expect(c.headerLines, ['Generated 12/24/2026', 'Owner: An']);
      expect(c.sections.first.rows, [
        ('Item name', 'Tivi Sony'),
        ('Brand', 'Sony'),
        ('Model', 'KD-55'),
        ('Serial number', 'SN-ABCDEFGH-4321'),
        ('Purchase date', '1/14/2025'),
        ('Retailer', 'Dien May Xanh'),
        ('Invoice number', 'INV-77'),
      ]);
      final all = [
        for (final s in c.sections) ...[
          for (final (label, value) in s.rows) '$label $value',
          s.text,
        ],
      ].join('\n');
      expect(all, isNot(contains('15')));
    });

    test('lists the main warranty and every coverage', () {
      expect(content().sections[1].rows, [
        ('Main warranty', 'Until 1/13/2027'),
        ('Care Plus', '1/14/2027 to 1/13/2028'),
        ('Return window', 'Until 1/21/2025'),
      ]);
    });

    test('an item with no warranty at all has no warranty block', () {
      final bare = Item(id: 'i1', name: 'Quat');
      final c = content(item: bare);
      expect(
        [for (final s in c.sections) s.heading],
        ['Product details', 'What is wrong'],
      );
      expect(c.sections.first.rows, [('Item name', 'Quat')]);
    });

    test('a sent claim shows its day and ticket, a draft neither', () {
      final sent = content().sections.last;
      expect(sent.rows, [
        ('Date sent', '12/20/2026'),
        ('Ticket number', 'RMA-7'),
      ]);
      expect(sent.text, 'Vertical lines on the screen');
      final draft = content(
        claim: _claim(status: ClaimStatus.draft, reference: null),
      ).sections.last;
      expect(draft.rows, isEmpty);
      expect(draft.text, 'Vertical lines on the screen');
    });

    test('the texts that decide the CJK fonts include what the user typed', () {
      expect(
        claimPackTexts(_item, _claim(), 'An'),
        containsAll([
          'An',
          'Tivi Sony',
          'SN-ABCDEFGH-4321',
          'Vertical lines on the screen',
          'RMA-7',
          'Care Plus',
        ]),
      );
    });
  });

  test('builds an openable PDF: text first, then one page per document '
      'page', () async {
    final pack = await build(
      exporter(
        ClaimPackImages(
          faultPhotos: [_jpg, _jpg],
          receipts: [
            [_jpg, _jpg],
          ],
          warrantyCards: [
            [_jpg],
          ],
        ),
      ),
    );
    expect(String.fromCharCodes(pack.pdf.sublist(0, 5)), '%PDF-');
    expect(pdfPageCount(pack.pdf), 4);
    final text = extractPdfText(pack.pdf);
    for (final expected in [
      'Warranty claim file',
      'SN-ABCDEFGH-4321',
      'Vertical lines on the screen',
      'RMA-7',
      'Care Plus',
      'Receipt',
      'Warranty card',
    ]) {
      expect(text, contains(expected));
    }
    expect(text, isNot(contains('15,990,000')));
    expect(pack.fileName, 'SmartWarranty-claim-20261224.pdf');
    expect(pack.preview, [9]);
    expect(
      (pack.faultPhotos, pack.receipts, pack.warrantyCards, pack.hasSerial),
      (2, 1, 1, true),
    );
    expect(pack.skippedImages, 0);
  });

  test('a claim with no images is a single page', () async {
    final pack = await build(exporter());
    expect(pdfPageCount(pack.pdf), 1);
    expect(extractPdfText(pack.pdf), isNot(contains('Fault photo')));
  });

  test(
    'an image that cannot be decoded is left out, counted and noted',
    () async {
      final pack = await build(
        exporter(
          ClaimPackImages(
            faultPhotos: [
              _jpg,
              Uint8List.fromList([1, 2, 3]),
            ],
            skipped: 1,
          ),
        ),
      );
      expect(pack.skippedImages, 2);
      expect(extractPdfText(pack.pdf), contains('2 images skipped'));
    },
  );

  test('a preview that cannot be drawn does not lose the file', () async {
    rasterizer.fail = true;
    final pack = await build(exporter());
    expect(pack.preview, isNull);
    expect(pdfPageCount(pack.pdf), 1);
  });

  test('sharing hands over the PDF and leaves nothing in the cache', () async {
    final e = exporter();
    final pack = await build(e);
    expect(await e.shareFile(pack), isA<Ok<void>>());
    expect(shared, [
      ('SmartWarranty-claim-20261224.pdf', 'application/pdf', pack.pdf.length),
    ]);
    expect(exports.listSync(), isEmpty);
  });

  test('saving tells a saved file from a picker the user left', () async {
    final e = exporter();
    final pack = await build(e);
    expect((await e.saveFile(pack) as Ok<bool>).value, isTrue);
    expect(saver.saved, [
      ('SmartWarranty-claim-20261224.pdf', pack.pdf.length),
    ]);
    saver.answer = const Ok(null);
    expect((await e.saveFile(pack) as Ok<bool>).value, isFalse);
    saver.answer = const Err(UnknownFailure('no picker'));
    expect(await e.saveFile(pack), isA<Err<bool>>());
    expect(exports.listSync(), isEmpty);
  });

  test(
    'a cache folder that cannot be written is a failure, not a crash',
    () async {
      final e = exporter();
      final pack = await build(e);
      await File(exports.path).create(recursive: true);
      expect(await e.shareFile(pack), isA<Err<void>>());
      expect(shared, isEmpty);
    },
  );
}
