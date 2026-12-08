import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:smart_warranty/core/crypto/crypto_service.dart';
import 'package:smart_warranty/core/crypto/file_cipher.dart';
import 'package:smart_warranty/core/files/attachment_store.dart';
import 'package:smart_warranty/core/files/device_storage.dart';
import 'package:smart_warranty/core/utils/result.dart';

class FakeStorage implements DeviceStorage {
  FakeStorage(this.free);
  int? free;
  final synced = <String>[];
  @override
  Future<int?> freeBytes(String path) async => free;
  @override
  Future<void> syncDirectory(String path) async => synced.add(path);
}

class FailingCipher extends FileCipher {
  FailingCipher(super.keyOf, {required this.failOn});
  final bool Function(String id) failOn;

  @override
  Future<FileCipher> detached() async => this;

  @override
  Stream<Uint8List> encrypt(String id, Uint8List plain) async* {
    yield Uint8List.fromList([1, 2, 3]);
    if (failOn(id)) throw const FileSystemException('disk gone');
    yield* super.encrypt(id, plain);
  }
}

Uint8List bytes(int n) => Uint8List.fromList(List.generate(n, (i) => i & 0xff));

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

const abc = '00000000-0000-4000-8000-000000000abc';
const keep = '00000000-0000-4000-8000-000000000001';
const gone = '00000000-0000-4000-8000-000000000002';
const orphan = '00000000-0000-4000-8000-000000000003';
const known = '00000000-0000-4000-8000-000000000004';
const fresh = '00000000-0000-4000-8000-000000000005';
const stale = '00000000-0000-4000-8000-000000000006';

void main() {
  late Directory root;
  late Directory cache;
  late Future<SecretKey> Function() key;
  late FileCipher cipher;
  late FakeStorage space;

  setUp(() async {
    final tmp = await Directory.systemTemp.createTemp('store_test');
    addTearDown(() => removeDir(tmp));
    root = Directory(p.join(tmp.path, 'docs'))..createSync();
    cache = Directory(p.join(tmp.path, 'cache'))..createSync();
    key = CryptoService(Uint8List.fromList(List.filled(32, 5))).fileKey;
    cipher = FileCipher(key);
    space = FakeStorage(null);
  });

  AttachmentStore store([FileCipher? c]) => AttachmentStore(
    root: root,
    cache: cache,
    cipher: c ?? cipher,
    storage: space,
  );

  test('put then read round-trips blob and thumbnail', () async {
    final blob = bytes(100000);
    final thumb = bytes(500);
    final r = await store().put(abc, blob, thumb);
    final stored = (r as Ok<StoredFiles>).value;
    expect(stored.blobPath, 'attachments/$abc.enc');
    expect(stored.thumbPath, 'thumbs/$abc.enc');
    expect(
      filesUnder(root),
      unorderedEquals([
        'attachments${p.separator}$abc.enc',
        'thumbs${p.separator}$abc.enc',
      ]),
    );
    final back = await store().readBytes(abc, stored.blobPath);
    expect((back as Ok<Uint8List>).value, blob);
    final th = await store().readBytes('thumb:$abc', stored.thumbPath!);
    expect((th as Ok<Uint8List>).value, thumb);
  });

  test('put reports the sha256 of the plain blob', () async {
    final blob = bytes(200000);
    final r = await store().put(abc, blob, bytes(5));
    final expected = (await Sha256().hash(blob)).bytes
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();
    expect((r as Ok<StoredFiles>).value.sha256, expected);
  });

  test('a file encrypted on the caller isolate still reads back', () async {
    final blob = bytes(150000);
    final file = File(p.join(root.path, 'attachments', 'old.enc'))
      ..createSync(recursive: true);
    final sink = file.openWrite();
    await sink.addStream(cipher.encrypt('old', blob));
    await sink.close();

    final back = await store().readBytes('old', 'attachments/old.enc');
    expect((back as Ok<Uint8List>).value, blob);
    final cached = await store().readToCache(
      'old',
      'attachments/old.enc',
      'pdf',
    );
    expect((cached as Ok<File>).value.readAsBytesSync(), blob);
  });

  test('put syncs the parent directories after renaming', () async {
    await store().put(abc, bytes(10), bytes(5));
    expect(space.synced, [
      p.join(root.path, 'attachments'),
      p.join(root.path, 'thumbs'),
    ]);
  });

  test('readThumbnail hides the thumbnail cipher id', () async {
    await store().put(abc, bytes(10), bytes(5));
    final r = await store().readThumbnail(abc, 'thumbs/$abc.enc');
    expect((r as Ok<Uint8List>).value, bytes(5));
  });

  test('put without thumbnail has no thumb path', () async {
    final r = await store().put(abc, bytes(10), null);
    expect((r as Ok<StoredFiles>).value.thumbPath, isNull);
  });

  test('failing blob write leaves no files and no .tmp', () async {
    final s = store(FailingCipher(key, failOn: (id) => id == abc));
    final r = await s.put(abc, bytes(10), bytes(5));
    expect(r, isA<Err<StoredFiles>>());
    expect(filesUnder(root), isEmpty);
  });

  test('failing thumbnail write removes the already written blob', () async {
    final s = store(
      FailingCipher(key, failOn: (id) => id.startsWith('thumb:')),
    );
    final r = await s.put(abc, bytes(10), bytes(5));
    expect(r, isA<Err<StoredFiles>>());
    expect(filesUnder(root), isEmpty);
  });

  test('not enough free space writes nothing', () async {
    space.free = 1000;
    final r = await store().put(abc, bytes(5000), null);
    expect((r as Err<StoredFiles>).failure, isA<StorageFullFailure>());
    expect(filesUnder(root), isEmpty);
  });

  test('unknown free space is allowed', () async {
    space.free = null;
    expect(await store().put(abc, bytes(5000), null), isA<Ok<StoredFiles>>());
  });

  test('read of a missing file is NotFound', () async {
    final r = await store().readBytes(abc, 'attachments/$abc.enc');
    expect((r as Err<Uint8List>).failure, isA<NotFoundFailure>());
  });

  test('read of a tampered file is a CryptoFailure', () async {
    await store().put(abc, bytes(100), null);
    final f = File(p.join(root.path, 'attachments', '$abc.enc'));
    final data = f.readAsBytesSync()..[20] ^= 1;
    f.writeAsBytesSync(data);
    final r = await store().readBytes(abc, 'attachments/$abc.enc');
    expect((r as Err<Uint8List>).failure, isA<CryptoFailure>());
  });

  test('readToCache decrypts into the cache directory', () async {
    final blob = bytes(300000);
    await store().put(abc, blob, null);
    final r = await store().readToCache(abc, 'attachments/$abc.enc', 'pdf');
    final file = (r as Ok<File>).value;
    expect(p.isWithin(cache.path, file.path), isTrue);
    expect(file.readAsBytesSync(), blob);
  });

  test('readToCache of a tampered file leaves nothing in the cache', () async {
    await store().put(abc, bytes(300000), null);
    final f = File(p.join(root.path, 'attachments', '$abc.enc'));
    final data = f.readAsBytesSync()..[f.lengthSync() - 1] ^= 1;
    f.writeAsBytesSync(data);
    final r = await store().readToCache(abc, 'attachments/$abc.enc', 'pdf');
    expect(r, isA<Err<File>>());
    expect(filesUnder(cache), isEmpty);
  });

  group('ids and paths stay inside the root', () {
    test('put refuses an id that climbs out of the root', () async {
      final r = await store().put('../x', bytes(10), bytes(5));
      expect(r, isA<Err<StoredFiles>>());
      expect(filesUnder(root.parent), isEmpty);
    });

    test('put refuses an id that lands on another file inside it', () async {
      await store().put(abc, bytes(10), bytes(5));
      final thumb = File(p.join(root.path, 'thumbs', '$abc.enc'));
      final before = thumb.readAsBytesSync();
      final r = await store().put('../thumbs/$abc', bytes(20), bytes(6));
      expect(r, isA<Err<StoredFiles>>());
      expect(thumb.readAsBytesSync(), before);
    });

    test('commit refuses an id that is not a UUID', () async {
      final staged = await store().put(abc, bytes(10), null, staged: true);
      final r = await store().commit(
        '../attachments/x',
        (staged as Ok<StoredFiles>).value,
      );
      expect(r, isA<Err<StoredFiles>>());
    });

    test('reads and deletes ignore paths outside the root', () async {
      final outside = File(p.join(root.parent.path, 'outside.enc'))
        ..writeAsBytesSync([1, 2, 3]);
      final s = store();
      expect(await s.readBytes(abc, '../outside.enc'), isA<Err<Uint8List>>());
      expect(
        await s.readToCache(abc, '../outside.enc', 'pdf'),
        isA<Err<File>>(),
      );
      expect(
        await s.readToCache('../../x', 'attachments/$abc.enc', 'pdf'),
        isA<Err<File>>(),
      );
      final reader = await s.detachedReader();
      await expectLater(
        reader.blob(abc, '../outside.enc').toList(),
        throwsA(isA<FileSystemException>()),
      );
      await expectLater(
        reader.thumbnail(abc, '../outside.enc'),
        throwsA(isA<FileSystemException>()),
      );
      await s.delete(['../outside.enc']);
      expect(outside.readAsBytesSync(), [1, 2, 3]);
    });
  });

  test('delete removes files and ignores missing ones', () async {
    final s = store();
    await s.put(abc, bytes(10), bytes(5));
    await s.delete(['attachments/$abc.enc', 'thumbs/$abc.enc', 'nope.enc']);
    expect(filesUnder(root), isEmpty);
  });

  test('cleanup removes stale .tmp files', () async {
    final s = store();
    await s.put(abc, bytes(10), null);
    File(p.join(root.path, 'attachments', 'x.enc.tmp')).writeAsBytesSync([1]);
    await s.cleanupOnStart();
    expect(filesUnder(root), ['attachments${p.separator}$abc.enc']);
  });
  group('staging', () {
    test('putStaged writes only under staging/', () async {
      final r = await store().put(abc, bytes(50), bytes(5), staged: true);
      final files = (r as Ok<StoredFiles>).value;
      expect(files.blobPath, 'staging/$abc.enc');
      expect(files.thumbPath, 'staging/$abc.thumb.enc');
      expect(
        filesUnder(root),
        unorderedEquals([
          p.join('staging', '$abc.enc'),
          p.join('staging', '$abc.thumb.enc'),
        ]),
      );
    });

    test('commit moves staged files to their final place', () async {
      final blob = bytes(70000);
      final staged = await store().put(abc, blob, bytes(5), staged: true);
      final r = await store().commit(abc, (staged as Ok<StoredFiles>).value);
      final files = (r as Ok<StoredFiles>).value;
      expect(files.blobPath, 'attachments/$abc.enc');
      expect(files.thumbPath, 'thumbs/$abc.enc');
      expect(
        filesUnder(root),
        unorderedEquals([
          p.join('attachments', '$abc.enc'),
          p.join('thumbs', '$abc.enc'),
        ]),
      );
      final back = await store().readBytes(abc, files.blobPath);
      expect((back as Ok<Uint8List>).value, blob);
      final th = await store().readThumbnail(abc, files.thumbPath!);
      expect((th as Ok<Uint8List>).value, bytes(5));
    });

    test('commit of a missing staged file fails and leaves nothing', () async {
      final r = await store().commit(
        abc,
        const StoredFiles(blobPath: 'staging/$abc.enc'),
      );
      expect(r, isA<Err<StoredFiles>>());
      expect(filesUnder(root), isEmpty);
    });

    test('cleanup wipes staging but keeps committed files', () async {
      final s = store();
      await s.put(keep, bytes(10), null);
      await s.put(gone, bytes(10), bytes(5), staged: true);
      await s.cleanupOnStart();
      expect(filesUnder(root), [p.join('attachments', '$keep.enc')]);
    });
  });
  group('orphan sweep', () {
    final now = DateTime.utc(2026, 6, 15, 12);

    void age(String relative, Duration by) {
      File(p.join(root.path, relative)).setLastModifiedSync(now.subtract(by));
    }

    test('removes old files that no row points to, keeps known ones', () async {
      final s = store();
      await s.put(orphan, bytes(10), bytes(5));
      await s.put(known, bytes(10), bytes(5));
      for (final f in [
        'attachments/$orphan.enc',
        'thumbs/$orphan.enc',
        'attachments/$known.enc',
        'thumbs/$known.enc',
      ]) {
        age(f, const Duration(days: 1));
      }
      final removed = await s.sweepOrphans({
        'attachments/$known.enc',
        'thumbs/$known.enc',
      }, now: now);
      expect(removed, 2);
      expect(
        filesUnder(root),
        unorderedEquals([
          p.join('attachments', '$known.enc'),
          p.join('thumbs', '$known.enc'),
        ]),
      );
    });

    test('leaves recent files alone: a commit may be in flight', () async {
      await store().put(fresh, bytes(10), null);
      age('attachments/$fresh.enc', const Duration(minutes: 5));
      expect(await store().sweepOrphans({}, now: now), 0);
      expect(filesUnder(root), hasLength(1));
    });

    test('does not touch staging/', () async {
      await store().put(stale, bytes(10), null, staged: true);
      age('staging/$stale.enc', const Duration(days: 2));
      expect(await store().sweepOrphans({}, now: now), 0);
      expect(filesUnder(root), hasLength(1));
    });
  });
}
