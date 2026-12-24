import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:smart_warranty/core/crypto/crypto_service.dart';
import 'package:smart_warranty/core/crypto/file_cipher.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/core/entitlements/feature_gate.dart';
import 'package:smart_warranty/core/files/attachment_processor.dart';
import 'package:smart_warranty/core/files/attachment_store.dart';
import 'package:smart_warranty/core/files/device_storage.dart';
import 'package:smart_warranty/core/files/pdf_rasterizer.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/attachments/application/attachment_use_cases.dart';
import 'package:smart_warranty/features/attachments/data/drift_attachment_repository.dart';
import 'package:smart_warranty/features/attachments/domain/attachment.dart';
import 'package:smart_warranty/features/attachments/domain/attachment_repository.dart';
import 'package:smart_warranty/features/items/application/item_use_cases.dart';
import 'package:smart_warranty/features/items/data/drift_item_repository.dart';
import 'package:smart_warranty/features/items/domain/item.dart';

class _NoPdfThumbs implements PdfRasterizer {
  @override
  Future<Uint8List?> firstPage(Uint8List pdf, {double dpi = 72}) async => null;
  @override
  Future<PdfPageImage?> page(Uint8List pdf, {required int index}) async => null;
  @override
  Stream<PdfPageImage> pages(Uint8List pdf, {required int limit}) =>
      const Stream.empty();
}

class _Storage implements DeviceStorage {
  int? free;
  @override
  Future<int?> freeBytes(String path) async => free;
  @override
  Future<void> syncDirectory(String path) async {}
}

class _FailingInsertRepo extends DriftAttachmentRepository {
  _FailingInsertRepo(super.db, super.clock);
  @override
  Future<Result<Attachment>> insert(Attachment a) async =>
      const Err(UnknownFailure('insert failed'));
}

T ok<T>(Result<T> r) {
  expect(r, isA<Ok<T>>(), reason: r is Err<T> ? '${r.failure}' : null);
  return (r as Ok<T>).value;
}

AppFailure fail(Result<Object?> r) {
  expect(r, isA<Err<Object?>>());
  return (r as Err<Object?>).failure;
}

Uint8List jpg() {
  final image = img.Image(width: 64, height: 48);
  img.fill(image, color: img.ColorRgb8(10, 120, 200));
  return img.encodeJpg(image);
}

Uint8List pdf(int size) => Uint8List(size)..setAll(0, '%PDF-1.4\n'.codeUnits);

List<String> filesUnder(Directory d) => d.existsSync()
    ? [
        for (final f in d.listSync(recursive: true).whereType<File>())
          p.relative(f.path, from: d.path),
      ]
    : [];

Future<void> removeDir(Directory dir) async {
  try {
    await dir.delete(recursive: true);
  } on FileSystemException {
    // A background delete of the same files may win the race.
  }
}

void main() {
  late Directory tmp;
  late Directory root;
  late AppDatabase db;
  late DateTime now;
  late _Storage space;
  late AttachmentStore store;
  late DriftItemRepository items;
  late DriftAttachmentRepository repo;
  late String itemId;
  late AppFailure? limit;

  DateTime clock() => now;

  CommitStagedAttachment committer({AttachmentRepository? repository}) =>
      CommitStagedAttachment(
        repo: repository ?? repo,
        store: Ok(store),
        clock: clock,
        limitCheck: (_, _) async => limit,
      );

  StageAttachment stager() => StageAttachment(
    store: Ok(store),
    processor: AttachmentProcessor(_NoPdfThumbs()),
  );

  AddAttachment adder({AttachmentRepository? repository}) => AddAttachment(
    items: items,
    stage: stager(),
    commit: committer(repository: repository),
  );

  Future<Attachment> addJpg({
    String name = 'bill.jpg',
    AttachmentKind kind = AttachmentKind.receipt,
  }) async => ok(
    await adder()(
      itemId: itemId,
      bytes: jpg(),
      fileName: name,
      kind: kind,
      source: AttachmentSource.gallery,
    ),
  );

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('att_test');
    addTearDown(() => removeDir(tmp));
    root = Directory(p.join(tmp.path, 'docs'))..createSync();
    now = DateTime.utc(2026, 6, 15, 10);
    limit = null;
    space = _Storage();
    final crypto = CryptoService(Uint8List.fromList(List.filled(32, 7)));
    store = AttachmentStore(
      root: root,
      cache: Directory(p.join(tmp.path, 'cache')),
      cipher: FileCipher(crypto.fileKey),
      storage: space,
    );
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    items = DriftItemRepository(db, Ok(crypto), clock);
    repo = DriftAttachmentRepository(db, clock);
    itemId = ok(
      await SaveItem(items, clock)(const Item(id: '', name: 'Tủ lạnh')),
    ).id;
  });

  group('AddAttachment', () {
    test('stores encrypted files and a row, readable back', () async {
      final a = await addJpg();
      expect(a.itemId, itemId);
      expect(a.mimeType, 'image/jpeg');
      expect(a.kind, AttachmentKind.receipt);
      expect(a.thumbPath, isNotNull);
      expect(
        filesUnder(root),
        unorderedEquals([
          p.join('attachments', '${a.id}.enc'),
          p.join('thumbs', '${a.id}.enc'),
        ]),
      );
      final content = ok(await OpenAttachment(repo, Ok(store))(a.id));
      final bytes = (content as InMemoryContent).bytes;
      expect(bytes.length, a.sizeBytes);
      expect(
        a.sha256,
        (await Sha256().hash(bytes)).bytes
            .map((b) => b.toRadixString(16).padLeft(2, '0'))
            .join(),
      );
      expect(img.decodeJpg(bytes), isNotNull);
    });

    test('unknown item leaves nothing behind', () async {
      final r = await adder()(
        itemId: 'nope',
        bytes: jpg(),
        fileName: 'a.jpg',
        kind: AttachmentKind.photo,
        source: AttachmentSource.camera,
      );
      expect(fail(r), isA<NotFoundFailure>());
      expect(filesUnder(root), isEmpty);
    });

    test('a soft-deleted item cannot receive attachments', () async {
      ok(await items.softDelete(itemId));
      final r = await adder()(
        itemId: itemId,
        bytes: jpg(),
        fileName: 'a.jpg',
        kind: AttachmentKind.photo,
        source: AttachmentSource.camera,
      );
      expect(fail(r), isA<NotFoundFailure>());
      expect(filesUnder(root), isEmpty);
    });

    test('limit check can refuse and leaves nothing behind', () async {
      limit = const ValidationFailure('free limit');
      final r = await adder()(
        itemId: itemId,
        bytes: jpg(),
        fileName: 'a.jpg',
        kind: AttachmentKind.photo,
        source: AttachmentSource.camera,
      );
      expect(fail(r).message, 'free limit');
      expect(filesUnder(root), isEmpty);
      expect(await db.select(db.attachments).get(), isEmpty);
    });

    test('invalid file gives no row and no files', () async {
      final r = await adder()(
        itemId: itemId,
        bytes: Uint8List.fromList(List.filled(100, 1)),
        fileName: 'a.bin',
        kind: AttachmentKind.other,
        source: AttachmentSource.file,
      );
      expect((fail(r) as ValidationFailure).errors, [
        AttachmentError.unsupportedType,
      ]);
      expect(filesUnder(root), isEmpty);
      expect(await db.select(db.attachments).get(), isEmpty);
    });

    test('no free space gives StorageFull, no row, no files', () async {
      space.free = 10;
      final r = await adder()(
        itemId: itemId,
        bytes: jpg(),
        fileName: 'a.jpg',
        kind: AttachmentKind.photo,
        source: AttachmentSource.camera,
      );
      expect(fail(r), isA<StorageFullFailure>());
      expect(filesUnder(root), isEmpty);
      expect(await db.select(db.attachments).get(), isEmpty);
    });

    test('failed row insert removes the written files', () async {
      final r = await adder(repository: _FailingInsertRepo(db, clock))(
        itemId: itemId,
        bytes: jpg(),
        fileName: 'a.jpg',
        kind: AttachmentKind.photo,
        source: AttachmentSource.camera,
      );
      expect(r, isA<Err<Attachment>>());
      expect(filesUnder(root), isEmpty);
    });

    test('blank file name falls back to a default', () async {
      expect((await addJpg(name: '   ')).fileName, 'attachment');
    });
  });

  group('other use cases', () {
    test('ChangeAttachmentKind updates kind and bumps rev', () async {
      final a = await addJpg();
      final changed = ok(
        await ChangeAttachmentKind(repo, () => Entitlement.free)(
          a.id,
          AttachmentKind.warrantyCard,
        ),
      );
      expect(changed.kind, AttachmentKind.warrantyCard);
      expect(changed.rev, a.rev + 1);
    });

    group('changing the kind of the free receipt', () {
      Future<Result<Attachment>> change(String id, Entitlement e) =>
          ChangeAttachmentKind(repo, () => e)(id, AttachmentKind.photo);

      Future<Attachment> receiptWithPhotos(int photos) async {
        final r = await addJpg(kind: AttachmentKind.receipt);
        for (var i = 0; i < photos; i++) {
          await addJpg(name: 'p$i.jpg', kind: AttachmentKind.photo);
        }
        return r;
      }

      test('is refused for Free when three files already count', () async {
        final r = await receiptWithPhotos(3);
        final failure = fail(await change(r.id, Entitlement.free));
        expect(failure, isA<BlockedFailure>());
        expect(
          (await repo.get(r.id) as Ok<Attachment>).value.kind,
          AttachmentKind.receipt,
        );
      });

      test('is allowed for Free while a slot is left', () async {
        final r = await receiptWithPhotos(2);
        ok(await change(r.id, Entitlement.free));
      });

      test('is allowed for Premium at any count', () async {
        final r = await receiptWithPhotos(3);
        ok(await change(r.id, Entitlement.premium));
      });
    });

    test('DeleteAttachment is soft: hidden, unreadable, files kept', () async {
      final a = await addJpg();
      final watch = WatchAttachments(repo);
      expect((await watch(itemId).first).map((e) => e.id), [a.id]);
      ok(await DeleteAttachment(repo)(a.id));
      expect(await watch(itemId).first, isEmpty);
      expect(
        fail(await OpenAttachment(repo, Ok(store))(a.id)),
        isA<NotFoundFailure>(),
      );
      expect(
        fail(
          await ChangeAttachmentKind(repo, () => Entitlement.free)(
            a.id,
            AttachmentKind.other,
          ),
        ),
        isA<NotFoundFailure>(),
      );
      expect(filesUnder(root), hasLength(2));
      expect((await repo.get(a.id) as Ok<Attachment>).value.deletedAt, now);
    });

    test('OpenThumbnail returns the thumbnail, null without one', () async {
      final withThumb = await addJpg();
      final open = OpenThumbnail(repo, Ok(store));
      final bytes = ok(await open(withThumb.id));
      expect(img.decodeJpg(bytes!), isNotNull);
      final pdfOnly = ok(
        await adder()(
          itemId: itemId,
          bytes: pdf(1000),
          fileName: 'm.pdf',
          kind: AttachmentKind.manual,
          source: AttachmentSource.file,
        ),
      );
      expect(ok(await open(pdfOnly.id)), isNull);
      ok(await DeleteAttachment(repo)(withThumb.id));
      expect(fail(await open(withThumb.id)), isA<NotFoundFailure>());
    });

    test('RestoreAttachment brings a deleted attachment back', () async {
      final a = await addJpg();
      ok(await DeleteAttachment(repo)(a.id));
      expect(await WatchAttachments(repo)(itemId).first, isEmpty);
      ok(await RestoreAttachment(repo)(a.id));
      final live = await WatchAttachments(repo)(itemId).first;
      expect(live.single.id, a.id);
      expect(live.single.deletedAt, isNull);
      expect(live.single.rev, a.rev + 2);
      expect(
        fail(await RestoreAttachment(repo)('missing')),
        isA<NotFoundFailure>(),
      );
    });

    test('files of 10 MB or more are read into memory, not cached', () async {
      final a = ok(
        await adder()(
          itemId: itemId,
          bytes: pdf(11 * 1024 * 1024),
          fileName: 'manual.pdf',
          kind: AttachmentKind.manual,
          source: AttachmentSource.file,
        ),
      );
      expect(a.thumbPath, isNull);
      final content = ok(await OpenAttachment(repo, Ok(store))(a.id));
      expect((content as InMemoryContent).bytes.length, 11 * 1024 * 1024);
      final cache = Directory(p.join(tmp.path, 'cache'));
      expect(
        cache.existsSync() ? cache.listSync() : <FileSystemEntity>[],
        isEmpty,
      );
    });
  });

  test('purging an item deletes its encrypted files, keeps others', () async {
    final doomed = await addJpg();
    final other = ok(
      await SaveItem(items, clock)(const Item(id: '', name: 'Máy giặt')),
    );
    final kept = ok(
      await adder()(
        itemId: other.id,
        bytes: jpg(),
        fileName: 'k.jpg',
        kind: AttachmentKind.photo,
        source: AttachmentSource.camera,
      ),
    );
    ok(await DeleteAttachment(repo)(doomed.id));
    now = DateTime.utc(2026, 6, 1);
    ok(await items.softDelete(itemId));
    now = DateTime.utc(2026, 7, 5);

    final count = await PurgeDeletedItems(items, Ok(store))(
      now.subtract(const Duration(days: 30)),
    );

    expect(count, 1);
    expect(
      filesUnder(root),
      unorderedEquals([
        p.join('attachments', '${kept.id}.enc'),
        p.join('thumbs', '${kept.id}.enc'),
      ]),
    );
    expect((await db.select(db.attachments).get()).map((r) => r.id), [kept.id]);
  });
  group('staged flow', () {
    Future<StagedAttachment> stage({
      AttachmentKind kind = AttachmentKind.receipt,
    }) async => ok(
      await stager()(
        bytes: jpg(),
        fileName: 'bill.jpg',
        kind: kind,
        source: AttachmentSource.gallery,
      ),
    );

    test('staging writes only under staging/ and no row', () async {
      final s = await stage();
      expect(s.kind, AttachmentKind.receipt);
      expect(s.thumbnail, isNotNull);
      expect(
        filesUnder(root),
        unorderedEquals([
          p.join('staging', '${s.id}.enc'),
          p.join('staging', '${s.id}.thumb.enc'),
        ]),
      );
      expect(await db.select(db.attachments).get(), isEmpty);
    });

    test('commit moves files into place and inserts the row', () async {
      final s = await stage();
      final a = ok(await committer()(itemId, s));
      expect(a.id, s.id);
      expect(a.kind, AttachmentKind.receipt);
      expect(
        filesUnder(root),
        unorderedEquals([
          p.join('attachments', '${s.id}.enc'),
          p.join('thumbs', '${s.id}.enc'),
        ]),
      );
    });

    test('a refused commit deletes the staged files', () async {
      final s = await stage();
      limit = const ValidationFailure('free limit');
      expect(fail(await committer()(itemId, s)).message, 'free limit');
      expect(filesUnder(root), isEmpty);
    });

    test('discard removes staged files', () async {
      final s = await stage();
      await DiscardStaged(Ok(store))([s]);
      expect(filesUnder(root), isEmpty);
    });

    test('apply commits additions and removes marked attachments', () async {
      final old = await addJpg(name: 'old.jpg');
      final s = await stage(kind: AttachmentKind.warrantyCard);
      final failed = await ApplyAttachmentChanges(
        committer(),
        DeleteAttachment(repo),
      )(itemId, add: [s], removeIds: [old.id]);
      expect(failed, 0);
      final live = await WatchAttachments(repo)(itemId).first;
      expect(live.map((a) => a.id), [s.id]);
      expect(live.single.kind, AttachmentKind.warrantyCard);
    });

    test(
      'apply removes before adding so a full item can swap a file',
      () async {
        final olds = [
          for (var i = 0; i < 3; i++) await addJpg(name: 'o$i.jpg'),
        ];
        final s = await stage(kind: AttachmentKind.photo);
        final capped = CommitStagedAttachment(
          repo: repo,
          store: Ok(store),
          clock: clock,
          limitCheck: (id, _) async =>
              (await WatchAttachments(repo)(id).first).length >= 3
              ? const ValidationFailure('free limit')
              : null,
        );
        final failed = await ApplyAttachmentChanges(
          capped,
          DeleteAttachment(repo),
        )(itemId, add: [s], removeIds: [olds.first.id]);
        expect(failed, 0);
        expect((await WatchAttachments(repo)(itemId).first).length, 3);
      },
    );

    test('apply counts changes that fail', () async {
      final s = await stage();
      final failed = await ApplyAttachmentChanges(
        committer(),
        DeleteAttachment(repo),
      )(itemId, add: [s], removeIds: ['missing']);
      expect(failed, 1);
    });
  });
  test('sweeping removes files whose row is gone, keeps live ones', () async {
    final live = await addJpg();
    final gone = await addJpg(name: 'gone.jpg');
    await (db.delete(db.attachments)..where((t) => t.id.equals(gone.id))).go();
    for (final f in filesUnder(root)) {
      File(p.join(root.path, f))
          .setLastModifiedSync(now.subtract(const Duration(days: 1)));
    }
    final removed = await SweepOrphanAttachments(repo, Ok(store), clock)();
    expect(removed, 2);
    expect(
      filesUnder(root),
      unorderedEquals([
        p.join('attachments', '${live.id}.enc'),
        p.join('thumbs', '${live.id}.enc'),
      ]),
    );
  });

  group('receipts copied to another item', () {
    late String otherId;

    CopyReceipts copier() => CopyReceipts(
      repo: repo,
      open: OpenAttachment(repo, Ok(store)),
      stage: stager(),
      commit: committer(),
    );

    Future<List<Attachment>> copies() => repo.watchByItem(otherId).first;

    setUp(() async {
      otherId = ok(await items.create(const Item(id: 'other', name: 'Loa'))).id;
    });

    test('hold the same bytes, and only receipts are copied', () async {
      final receipt = await addJpg();
      await addJpg(name: 'tv.jpg', kind: AttachmentKind.photo);
      final open = OpenAttachment(repo, Ok(store));

      expect(await copier()(itemId, otherId), 0);

      final copy = (await copies()).single;
      expect(copy.id, isNot(receipt.id));
      expect(copy.kind, AttachmentKind.receipt);
      expect(copy.fileName, 'bill.jpg');
      expect(copy.source, AttachmentSource.gallery);
      expect(copy.thumbPath, isNotNull);
      final before = ok(await open(receipt.id)) as InMemoryContent;
      final after = ok(await open(copy.id)) as InMemoryContent;
      expect(after.bytes, before.bytes);
    });

    test('outlive the item they came from', () async {
      final receipt = await addJpg();
      await copier()(itemId, otherId);
      await store.delete([receipt.blobPath, ?receipt.thumbPath]);
      final copy = (await copies()).single;
      expect(await OpenAttachment(repo, Ok(store))(copy.id), isA<Ok<Object>>());
    });

    test('a file that cannot be read is counted, the rest is copied', () async {
      final broken = await addJpg(name: 'page1.jpg');
      await addJpg(name: 'page2.jpg');
      await store.delete([broken.blobPath]);

      expect(await copier()(itemId, otherId), 1);
      expect((await copies()).single.fileName, 'page2.jpg');
    });

    test('a file over the Free limit is counted', () async {
      await addJpg();
      limit = const BlockedFailure(BlockReason.attachmentsLimit);
      expect(await copier()(itemId, otherId), 1);
      expect(await copies(), isEmpty);
    });
  });
}
