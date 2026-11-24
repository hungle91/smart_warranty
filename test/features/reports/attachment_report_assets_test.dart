import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/files/pdf_rasterizer.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/attachments/application/attachment_use_cases.dart';
import 'package:smart_warranty/features/attachments/domain/attachment.dart';
import 'package:smart_warranty/features/attachments/domain/attachment_repository.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/reports/data/attachment_report_assets.dart';

Attachment _att(String id, AttachmentKind kind, {String mime = 'image/jpeg'}) =>
    Attachment(
      id: id,
      itemId: 'i1',
      kind: kind,
      mimeType: mime,
      fileName: id,
      blobPath: id,
      sizeBytes: 1,
      sha256: 'x',
      source: AttachmentSource.file,
      createdAt: DateTime.utc(2026),
    );

class _Repo implements AttachmentRepository {
  _Repo(this.list);

  final List<Attachment> list;

  @override
  Stream<List<Attachment>> watchByItem(String itemId) => Stream.value(list);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Open implements OpenAttachment {
  @override
  Future<Result<AttachmentContent>> call(String id) async => id == 'lost'
      ? const Err(NotFoundFailure('gone'))
      : Ok(InMemoryContent(Uint8List.fromList([id.length]), 'image/jpeg'));
}

class _Rasterizer implements PdfRasterizer {
  @override
  Future<Uint8List?> firstPage(Uint8List pdf, {double dpi = 72}) async =>
      Uint8List.fromList([99]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  const item = Item(id: 'i1', name: 'Washer');

  AttachmentReportAssets assets(List<Attachment> list) =>
      AttachmentReportAssets(
        repository: _Repo(list),
        open: _Open(),
        rasterizer: _Rasterizer(),
      );

  test(
    'takes the first photo and every receipt, PDF as its first page',
    () async {
      final r = await assets([
        _att('p1', AttachmentKind.photo),
        _att('photo-two', AttachmentKind.photo),
        _att('r1', AttachmentKind.receipt),
        _att('rr2', AttachmentKind.receipt, mime: 'application/pdf'),
        _att('manual', AttachmentKind.manual),
      ]).load(item, photo: true, receipts: true);
      expect(r.photo, [2]);
      expect(r.receipts, [
        [2],
        [99],
      ]);
      expect(r.skipped, 0);
    },
  );

  test('an unreadable attachment is counted, not thrown', () async {
    final r = await assets([
      _att('lost', AttachmentKind.photo),
      _att('lost', AttachmentKind.receipt),
      _att('r2', AttachmentKind.receipt),
    ]).load(item, photo: true, receipts: true);
    expect(r.photo, isNull);
    expect(r.receipts.length, 1);
    expect(r.skipped, 2);
  });

  test('reads nothing that was not asked for', () async {
    final r = await assets([
      _att('p1', AttachmentKind.photo),
      _att('r1', AttachmentKind.receipt),
    ]).load(item, photo: false, receipts: false);
    expect(r.photo, isNull);
    expect(r.receipts, isEmpty);
  });
}
