import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/files/pdf_rasterizer.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/attachments/application/attachment_use_cases.dart';
import 'package:smart_warranty/features/attachments/domain/attachment.dart';
import 'package:smart_warranty/features/claim/data/claim_pack_assets.dart';
import 'package:smart_warranty/features/claim/domain/claim_pack.dart';
import 'package:smart_warranty/features/service_history/domain/claim.dart';

import '../../support/attachment_fakes.dart';

Attachment _file(
  String id,
  AttachmentKind kind, {
  String? eventId,
  String mimeType = 'image/jpeg',
}) => Attachment(
  id: id,
  itemId: 'i1',
  serviceEventId: eventId,
  kind: kind,
  mimeType: mimeType,
  fileName: id,
  blobPath: id,
  sizeBytes: 1,
  sha256: 'x',
  source: AttachmentSource.file,
  createdAt: DateTime.utc(2026),
);

class _Open implements OpenAttachment {
  @override
  Future<Result<AttachmentContent>> call(String id) async =>
      id.startsWith('lost')
      ? const Err(NotFoundFailure('gone'))
      : Ok(
          InMemoryContent(
            Uint8List.fromList(id.codeUnits),
            id.endsWith('pdf') ? 'application/pdf' : 'image/jpeg',
          ),
        );
}

class _Rasterizer implements PdfRasterizer {
  var pageCount = 8;
  final limits = <int>[];

  @override
  Stream<PdfPageImage> pages(Uint8List pdf, {required int limit}) async* {
    limits.add(limit);
    if (String.fromCharCodes(pdf).startsWith('bad')) {
      throw StateError('PDF has no readable page');
    }
    // Like the real one, one page more than the limit when there are more.
    for (var i = 0; i <= limit && i < pageCount; i++) {
      yield PdfPageImage(png: Uint8List.fromList([i]), width: 1, height: 1);
    }
  }

  @override
  Future<Uint8List?> firstPage(Uint8List pdf, {double dpi = 72}) async => null;

  @override
  Future<PdfPageImage?> page(Uint8List pdf, {required int index}) async => null;
}

final _claim = Claim(
  id: 'c1',
  itemId: 'i1',
  date: DateTime.utc(2026, 12, 20),
  createdAt: DateTime.utc(2026, 12, 20),
  updatedAt: DateTime.utc(2026, 12, 20),
);

void main() {
  late _Rasterizer rasterizer;

  setUp(() => rasterizer = _Rasterizer());

  Future<ClaimPackImages> load(List<Attachment> files) => ClaimPackAssets(
    repository: FakeAttachmentRepository(files),
    open: _Open(),
    rasterizer: rasterizer,
  ).load(_claim);

  List<int> ids(Uint8List bytes) => bytes;

  test('takes the claim\'s fault photos and the item\'s receipts and '
      'warranty cards, nothing else', () async {
    final images = await load([
      _file('photo', AttachmentKind.photo),
      _file('manual', AttachmentKind.manual),
      _file('r1', AttachmentKind.receipt),
      _file('r2', AttachmentKind.receipt),
      _file('w1', AttachmentKind.warrantyCard),
      _file('f1', AttachmentKind.faultPhoto, eventId: 'c1'),
      _file('f2', AttachmentKind.faultPhoto, eventId: 'c1'),
      _file('other', AttachmentKind.faultPhoto, eventId: 'c2'),
    ]);
    String name(Uint8List b) => String.fromCharCodes(b);
    expect([for (final b in images.faultPhotos) name(b)], ['f1', 'f2']);
    expect([for (final f in images.receipts) name(f.single)], ['r1', 'r2']);
    expect([for (final f in images.warrantyCards) name(f.single)], ['w1']);
    expect(images.skipped, 0);
  });

  test('a PDF receipt gives its first five pages', () async {
    final images = await load([
      _file('r.pdf', AttachmentKind.receipt, mimeType: 'application/pdf'),
    ]);
    expect(
      [for (final p in images.receipts.single) ids(p).single],
      [0, 1, 2, 3, 4],
    );
    expect(rasterizer.limits, [claimPackPagesPerFile]);
  });

  test('a short PDF gives the pages it has', () async {
    rasterizer.pageCount = 2;
    final images = await load([
      _file('w.pdf', AttachmentKind.warrantyCard, mimeType: 'application/pdf'),
    ]);
    expect(images.warrantyCards.single, hasLength(2));
  });

  test('files that cannot be read or drawn are counted and left out', () async {
    final images = await load([
      _file('lost1', AttachmentKind.receipt),
      _file('bad.pdf', AttachmentKind.receipt, mimeType: 'application/pdf'),
      _file('r1', AttachmentKind.receipt),
      _file('lost2', AttachmentKind.faultPhoto, eventId: 'c1'),
    ]);
    expect(images.receipts, hasLength(1));
    expect(images.faultPhotos, isEmpty);
    expect(images.skipped, 3);
  });
}
