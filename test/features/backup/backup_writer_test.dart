import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:archive/archive.dart' hide Sha256;
import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/crypto/backup_cipher.dart';
import 'package:smart_warranty/core/crypto/backup_key.dart';
import 'package:smart_warranty/core/files/device_storage.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/backup/application/backup_writer.dart';
import 'package:smart_warranty/features/backup/domain/backup.dart';

const _password = 'a long enough password';

/// True only in the isolate that runs the tests: isolates do not share statics.
var _onMain = false;

class _Reader implements BackupFileReader {
  const _Reader(this.files, this.thumbs);

  final Map<String, Uint8List> files;
  final Map<String, Uint8List> thumbs;

  @override
  Stream<List<int>> open(BackupFileRef file) async* {
    final bytes = file.thumbnail ? thumbs[file.id]! : files[file.id]!;
    for (var i = 0; i < bytes.length; i += 50000) {
      yield bytes.sublist(i, min(i + 50000, bytes.length));
    }
  }
}

class _Source implements BackupSource {
  _Source({
    this.files = const {},
    this.thumbs = const {},
    this.failRead,
    this.skippedFields = 0,
    this.reader,
  });

  final tables = const {
    'items': ['{"id":"a","serial":"SN-123"}'],
  };
  final Map<String, Uint8List> files;
  final Map<String, Uint8List> thumbs;
  final AppFailure? failRead;
  final int skippedFields;

  /// Reads the files instead of the plain [_Reader].
  final BackupFileReader? reader;

  @override
  Future<Result<BackupData>> read(BackupOptions options) async {
    if (failRead != null) return Err(failRead!);
    return Ok(
      BackupData(
        schemaVersion: 5,
        tables: tables,
        skippedFields: skippedFields,
        files: [
          if (options.includeFiles)
            for (final e in files.entries)
              BackupFileRef(
                id: e.key,
                size: e.value.length,
                blobPath: 'x',
                thumbPath: thumbs.containsKey(e.key) ? 't' : null,
                thumbnail: options.thumbnailsOnly && thumbs.containsKey(e.key),
              ),
        ],
      ),
    );
  }

  @override
  Future<BackupFileReader> fileReader() async =>
      reader ?? _Reader(files, thumbs);
}

class _Storage implements DeviceStorage {
  _Storage([this.free]);

  final int? free;

  @override
  Future<int?> freeBytes(String path) async => free;

  @override
  Future<void> syncDirectory(String path) async {}
}

_Source _flaky(
  Map<String, Uint8List> files, {
  Set<String> unreadable = const {},
  Set<String> breakMidway = const {},
}) => _Source(
  files: files,
  reader: _FlakyReader(files, unreadable: unreadable, breakMidway: breakMidway),
);

Uint8List _bytes(int n, int seed) =>
    Uint8List.fromList(List.generate(n, (i) => (i * 7 + seed) & 0xff));

Future<String> _sha(List<int> bytes) async {
  final sink = Sha256().newHashSink()
    ..add(bytes)
    ..close();
  return (await sink.hash()).bytes
      .map((b) => b.toRadixString(16).padLeft(2, '0'))
      .join();
}

void main() {
  late Directory tmp;
  late Directory dir;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('backup_test');
    dir = Directory('${tmp.path}/backups');
  });
  tearDown(() => tmp.delete(recursive: true));

  BackupWriter writer(
    BackupSource source, {
    DeviceStorage? storage,
    int iterations = 1000,
    AppFailure? openFailure,
  }) => BackupWriter(
    source: source,
    dir: dir,
    storage: storage ?? _Storage(),
    clock: () => DateTime.utc(2026, 6, 15, 10, 30),
    appVersion: '1.0.0',
    iterations: iterations,
    openFailure: openFailure,
  );

  Future<List<BackupEvent>> run(
    BackupWriter w, {
    String password = _password,
    BackupOptions options = const BackupOptions(),
  }) => w.start(password, options).events.toList();

  Future<Archive> open(BackupReady ready, {String password = _password}) async {
    final out = BytesBuilder(copy: false);
    await for (final c in BackupCipher(
      iterations: 1000,
    ).decrypt(File(ready.path).openRead(), password)) {
      out.add(c);
    }
    return ZipDecoder().decodeBytes(out.takeBytes());
  }

  Map<String, dynamic> manifest(Archive zip) =>
      jsonDecode(utf8.decode(zip.findFile('manifest.json')!.content))
          as Map<String, dynamic>;

  test(
    'a full backup holds data, files that match their sha256, manifest',
    () async {
      final files = {'f1': _bytes(120000, 1), 'f2': _bytes(10, 2)};
      final events = await run(writer(_Source(files: files)));
      final last = events.whereType<BackupProgress>().last;
      expect([last.done, last.total], [4, 4]); // items, 2 files, manifest
      final ready = events.last as BackupReady;
      expect(ready.bytes, File(ready.path).lengthSync());
      expect(ready.bytes, greaterThan(120000));
      final zip = await open(ready);

      expect(zip.findFile('files/f1')!.content, files['f1']);
      final m = manifest(zip);
      expect(m['format'], 'smart-warranty-backup');
      expect(m['formatVersion'], 1);
      expect(m['schemaVersion'], 5);
      expect(m['appVersion'], '1.0.0');
      expect(m['attachmentsIncluded'], isTrue);
      expect(m['thumbnailsOnly'], isFalse);
      expect(m['counts']['items'], 1);
      final listed = {for (final f in m['files']) f['id']: f};
      expect(listed.keys, files.keys);
      for (final e in files.entries) {
        expect(listed[e.key]['sha256'], await _sha(e.value));
        expect(listed[e.key]['size'], e.value.length);
        expect(listed[e.key]['path'], 'files/${e.key}');
        expect(listed[e.key]['thumbnail'], isFalse);
      }
      expect(
        utf8.decode(zip.findFile('data/items.jsonl')!.content),
        contains('SN-123'),
      );
    },
  );

  test('files are read on the worker, not on the main isolate', () async {
    _onMain = true;
    final events = await run(
      writer(
        _Source(files: {'f1': _bytes(1, 0)}, reader: const _WhereReader()),
      ),
    );
    final zip = await open(events.last as BackupReady);
    expect(zip.findFile('files/f1')!.content, [0]);
  });

  test('the Free backup has no files/ and says so', () async {
    final events = await run(
      writer(_Source(files: {'f1': _bytes(100, 1)})),
      options: const BackupOptions(includeFiles: false),
    );
    final zip = await open(events.last as BackupReady);
    expect(zip.files.where((f) => f.name.startsWith('files/')), isEmpty);
    expect(manifest(zip)['attachmentsIncluded'], isFalse);
    expect(manifest(zip)['files'], isEmpty);
  });

  test('thumbnails only marks each file it shrank in the manifest', () async {
    final thumb = _bytes(300, 9);
    final events = await run(
      writer(
        _Source(
          files: {'f1': _bytes(5000, 1), 'f2': _bytes(5000, 2)},
          thumbs: {'f1': thumb},
        ),
      ),
      options: const BackupOptions(thumbnailsOnly: true),
    );
    final zip = await open(events.last as BackupReady);
    final m = manifest(zip);
    expect(m['thumbnailsOnly'], isTrue);
    expect(
      {for (final f in m['files']) f['id']: f['thumbnail']},
      {'f1': true, 'f2': false},
    );
    expect(zip.findFile('files/f1')!.content, thumb);
    expect(zip.findFile('files/f2')!.content, _bytes(5000, 2));
  });

  test('thumbnails only with nothing to shrink says no thumbnails', () async {
    final events = await run(
      writer(_Source(files: {'f1': _bytes(5000, 1)})),
      options: const BackupOptions(thumbnailsOnly: true),
    );
    final m = manifest(await open(events.last as BackupReady));
    expect(m['thumbnailsOnly'], isFalse);
    expect(m['files'].single['thumbnail'], isFalse);
  });

  test('a password under 8 characters is refused', () async {
    final events = await run(writer(_Source()), password: 'short 1');
    final failed = events.single as BackupFailed;
    expect(failed.failure, isA<ValidationFailure>());
    expect((failed.failure as ValidationFailure).errors, [
      BackupPasswordError.tooShort,
    ]);
    expect(dir.existsSync() ? dir.listSync() : const [], isEmpty);
  });

  test('eight characters are enough, counted as characters', () async {
    expect(checkBackupPassword('12345678'), isNull);
    expect(checkBackupPassword('mật khẩu'), isNull);
    expect(checkBackupPassword('1234567'), isNotNull);
  });

  test('a source that cannot be read fails the backup', () async {
    final events = await run(
      writer(_Source(failRead: const CryptoFailure('no key'))),
    );
    expect((events.single as BackupFailed).failure, isA<CryptoFailure>());
  });

  test(
    'a database that failed to open is neither estimated nor backed up',
    () async {
      const failure = UnknownFailure('db open failed');
      final w = writer(
        _Source(files: {'f1': _bytes(100, 1)}),
        openFailure: failure,
      );

      final estimate = await w.estimate(const BackupOptions());
      expect((estimate as Err<BackupEstimate>).failure, same(failure));
      final events = await run(w);
      expect((events.single as BackupFailed).failure, same(failure));
      expect(dir.existsSync() ? dir.listSync() : const [], isEmpty);
    },
  );

  test('too little free space reports storageFull', () async {
    final events = await run(
      writer(_Source(files: {'f1': _bytes(1000, 1)}), storage: _Storage(10)),
    );
    expect((events.single as BackupFailed).failure, isA<StorageFullFailure>());
  });

  test('cancelling halfway stops the worker and leaves no file', () async {
    final started = File('${tmp.path}/started');
    final job = writer(
      _Source(
        files: {'f1': _bytes(1, 0)},
        reader: _EndlessReader(started.path),
      ),
    ).start(_password, const BackupOptions());
    final seen = <BackupEvent>[];
    final closed = Completer<void>();
    job.events.listen(seen.add, onDone: closed.complete);
    while (!started.existsSync()) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    final watch = Stopwatch()..start();
    await job.cancel();
    await closed.future;
    expect(
      watch.elapsed,
      lessThan(const Duration(seconds: 2)),
      reason: 'the worker stops by itself; the kill after 3 s is a fallback',
    );
    expect(seen.whereType<BackupReady>(), isEmpty);
    expect(dir.listSync(), isEmpty);
  });

  test('the wrong password cannot open the result', () async {
    final events = await run(writer(_Source()));
    await expectLater(
      open(events.last as BackupReady, password: 'another long password'),
      throwsA(isA<WrongPasswordException>()),
    );
  });

  test('200 MB of files are written in full', () async {
    final events = await run(writer(_BigSource(200 * 1024 * 1024)));
    final ready = events.last as BackupReady;
    expect(File(ready.path).lengthSync(), greaterThan(200 * 1024 * 1024));
  }, timeout: const Timeout(Duration(minutes: 5)));

  test('cancelling while the key is still being made leaves nothing', () async {
    final job = writer(
      _Source(files: {'f1': _bytes(1000, 1)}),
      iterations: 2000000,
    ).start(_password, const BackupOptions());
    final closed = Completer<void>();
    job.events.listen((_) {}, onDone: closed.complete);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    await job.cancel();
    await closed.future;
    expect(dir.listSync(), isEmpty);
  });

  test('fields the source could not read are reported', () async {
    final events = await run(writer(_Source(skippedFields: 2)));
    expect((events.last as BackupReady).skippedFields, 2);
  });

  test('a file that cannot be opened is skipped and counted', () async {
    final good = _bytes(1000, 1);
    final events = await run(
      writer(_flaky({'good': good, 'bad': _bytes(10, 2)}, unreadable: {'bad'})),
    );
    final ready = events.last as BackupReady;
    expect(ready.skippedFiles, 1);
    final zip = await open(ready);
    expect([for (final f in manifest(zip)['files']) f['id']], ['good']);
    expect(zip.findFile('files/bad'), isNull);
    expect(zip.findFile('files/good')!.content, good);
    final last = events.whereType<BackupProgress>().last;
    expect(last.done, last.total);
  });

  test(
    'a file that fails halfway fails the backup and leaves nothing',
    () async {
      final events = await run(
        writer(_flaky({'big': _bytes(200000, 1)}, breakMidway: {'big'})),
      );
      expect((events.last as BackupFailed).failure, isA<UnknownFailure>());
      expect(dir.listSync(), isEmpty);
    },
  );

  test('an archive with too many entries is reported as too large', () async {
    final w = BackupWriter(
      source: _Source(files: {'a': _bytes(1, 1), 'b': _bytes(1, 1)}),
      dir: dir,
      storage: _Storage(),
      clock: () => DateTime.utc(2026, 6, 15),
      iterations: 1000,
      maxEntries: 3,
    );
    final events = await run(w);
    final failure = (events.single as BackupFailed).failure;
    expect(failure, isA<ValidationFailure>());
    expect((failure as ValidationFailure).errors, [BackupLimitError.tooLarge]);
    expect(dir.existsSync() ? dir.listSync() : const [], isEmpty);
  });

  test(
    'a backup under a kept key opens with the password of that key',
    () async {
      final files = {'f1': _bytes(120000, 1)};
      final key = await BackupCipher(iterations: 1000).deriveKey(_password);

      final events = await writer(_Source(files: files))
          .startWithKey(key, const BackupOptions())
          .events
          .toList();

      final zip = await open(events.last as BackupReady);
      expect(zip.findFile('files/f1')!.content, files['f1']);
      expect(manifest(zip)['counts']['items'], 1);
    },
  );

  test('a kept key of the wrong shape fails and leaves no file', () async {
    final key = BackupKey(
      bytes: Uint8List(5),
      salt: Uint8List(16),
      iterations: 1000,
    );

    final events = await writer(_Source())
        .startWithKey(key, const BackupOptions())
        .events
        .toList();

    expect(events.single, isA<BackupFailed>());
    expect(dir.listSync(), isEmpty);
  });
}

class _WhereReader implements BackupFileReader {
  const _WhereReader();

  @override
  Stream<List<int>> open(BackupFileRef file) async* {
    yield [_onMain ? 1 : 0];
  }
}

/// Never runs out of bytes, and leaves a file behind once it has started.
class _EndlessReader implements BackupFileReader {
  const _EndlessReader(this.started);

  final String started;

  @override
  Stream<List<int>> open(BackupFileRef file) async* {
    final piece = Uint8List(64 * 1024);
    File(started).createSync();
    while (true) {
      yield piece;
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
  }
}

class _BigReader implements BackupFileReader {
  const _BigReader();

  @override
  Stream<List<int>> open(BackupFileRef file) async* {
    final piece = Uint8List(64 * 1024)..fillRange(0, 64 * 1024, 7);
    for (var sent = 0; sent < file.size; sent += piece.length) {
      yield piece;
    }
  }
}

class _BigSource implements BackupSource {
  _BigSource(this.total);

  final int total;

  @override
  Future<Result<BackupData>> read(BackupOptions options) async => Ok(
    BackupData(
      schemaVersion: 5,
      tables: const {'items': []},
      files: [
        for (var i = 0; i < 4; i++)
          BackupFileRef(id: 'big$i', size: total ~/ 4, blobPath: 'x'),
      ],
    ),
  );

  @override
  Future<BackupFileReader> fileReader() async => const _BigReader();
}

class _FlakyReader extends _Reader {
  const _FlakyReader(
    Map<String, Uint8List> files, {
    this.unreadable = const {},
    this.breakMidway = const {},
  }) : super(files, const {});

  final Set<String> unreadable;
  final Set<String> breakMidway;

  @override
  Stream<List<int>> open(BackupFileRef file) async* {
    if (unreadable.contains(file.id)) throw const FileSystemException('gone');
    var n = 0;
    await for (final piece in super.open(file)) {
      yield piece;
      if (breakMidway.contains(file.id) && ++n == 1) {
        throw const FileSystemException('disk error');
      }
    }
  }
}
