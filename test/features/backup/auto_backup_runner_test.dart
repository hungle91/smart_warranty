import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/crypto/backup_key.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/backup/application/auto_backup_runner.dart';
import 'package:smart_warranty/features/backup/domain/auto_backup.dart';
import 'package:smart_warranty/features/backup/domain/backup.dart';
import 'package:smart_warranty/features/backup/domain/backup_folder.dart';

import '../../support/backup_folder_fakes.dart';

class _Store implements AutoBackupStore {
  AutoBackupConfig config = const AutoBackupConfig();
  AutoBackupState state = const AutoBackupState();
  DateTime? backedUpAt;

  @override
  Future<({AutoBackupConfig config, AutoBackupState state})> read() async =>
      (config: config, state: state);

  @override
  Future<void> writeConfig(AutoBackupConfig config) async =>
      this.config = config;

  @override
  Future<void> writeState(AutoBackupState state) async => this.state = state;

  @override
  Future<void> markBackedUp(DateTime at) async => backedUpAt = at;
}

class _Vault implements BackupKeyVault {
  Result<BackupKey?> kept = Ok(_key(1));
  var reads = 0;

  @override
  Future<Result<BackupKey?>> read() async {
    reads++;
    return kept;
  }

  @override
  Future<Result<void>> write(BackupKey key) async => const Ok(null);

  @override
  Future<Result<void>> delete() async => const Ok(null);
}

class _Source implements BackupSource {
  var items = ['{"id":"a"}'];
  AppFailure? failure;

  @override
  Future<Result<BackupData>> read(BackupOptions options) async =>
      failure == null
      ? Ok(
          BackupData(
            schemaVersion: 10,
            tables: {'items': items},
            files: const [],
          ),
        )
      : Err(failure!);

  @override
  Future<BackupFileReader> fileReader() => throw UnimplementedError();
}

class _Lock implements AutoBackupLock {
  var free = true;
  var held = false;

  @override
  Future<bool> take() async => held = free;

  @override
  Future<void> release() async => held = false;
}

class _Job implements BackupJob {
  _Job(this._last);

  final BackupEvent? _last;

  @override
  Stream<BackupEvent> get events =>
      Stream.fromIterable([const BackupProgress(1, 1), ?_last]);

  @override
  Future<void> cancel() async {}
}

BackupKey _key(int seed) => BackupKey(
  bytes: Uint8List.fromList(List.filled(32, seed)),
  salt: Uint8List.fromList(List.filled(16, seed)),
  iterations: 1000,
);

void main() {
  const bytes = 5000;
  late Directory tmp;
  late _Store store;
  late _Vault vault;
  late _Source source;
  late _Lock lock;
  late FakeBackupFolder folder;
  late DateTime now;
  var allowed = true;
  var busy = false;
  var writes = <(BackupKey, BackupOptions)>[];
  BackupEvent? Function()? writeResult;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('auto_backup');
    folder = FakeBackupFolder(place: BackupPlace.removable);
    store = _Store()
      ..config = AutoBackupConfig(
        enabled: true,
        folder: folder.info,
        installTag: 'k3x9',
        keep: 2,
      );
    vault = _Vault();
    source = _Source();
    lock = _Lock();
    now = DateTime(2026, 12, 25, 10);
    allowed = true;
    busy = false;
    writes = [];
    writeResult = null;
  });

  tearDown(() => tmp.delete(recursive: true));

  BackupReady ready() {
    final file = File('${tmp.path}/out-${writes.length}.swbackup')
      ..writeAsBytesSync(Uint8List(bytes));
    return BackupReady(file.path, bytes: bytes);
  }

  AutoBackupRunner runner() => AutoBackupRunner(
    store: store,
    vault: vault,
    folder: folder,
    source: source,
    write: (key, options) async {
      writes.add((key, options));
      return _Job(writeResult == null ? ready() : writeResult!());
    },
    allowed: () async => allowed,
    busy: () async => busy,
    lock: lock,
    clock: () => now,
  );

  String nameAt(DateTime time) => autoBackupFileName('k3x9', time);

  List<String> tempFiles() => [for (final e in tmp.listSync()) e.path];

  test('writes a backup into the folder and notes it', () async {
    final outcome = await runner().run() as AutoBackupWritten;

    expect(outcome.name, nameAt(now));
    expect((outcome.bytes, outcome.versions), (bytes, 1));
    expect(folder.files, {nameAt(now): bytes});
    expect(store.state.lastSuccessAt, now);
    expect(store.state.lastBytes, bytes);
    expect(store.state.versions, 1);
    expect(store.state.lastDigest, isNotEmpty);
    expect(store.state.failingSince, isNull);
    expect(store.backedUpAt, now);
    expect(tempFiles(), isEmpty);
    expect(lock.held, isFalse);
  });

  test('a folder changed while it ran is not said to hold a backup', () async {
    const other = BackupFolderInfo(
      token: 'another-folder',
      name: 'Card',
      place: BackupPlace.removable,
    );
    writeResult = () {
      // The user picks another folder while the backup is being written.
      store
        ..config = store.config.copyWith(folder: other)
        ..state = const AutoBackupState();
      return ready();
    };

    final outcome = await runner().run() as AutoBackupSkipped;

    expect(outcome.reason, AutoBackupSkip.busy);
    expect(store.state.lastSuccessAt, isNull);
    expect(store.state.lastDigest, isEmpty);
    expect(store.backedUpAt, isNull);
    expect(tempFiles(), isEmpty);
    expect(lock.held, isFalse);
  });

  test('uses the kept key and the options of the config', () async {
    store.config = AutoBackupConfig(
      enabled: true,
      folder: folder.info,
      installTag: 'k3x9',
      thumbnailsOnly: true,
    );

    await runner().run();

    final (key, options) = writes.single;
    expect(key.mark, _key(1).mark);
    expect((options.includeFiles, options.thumbnailsOnly), (true, true));
  });

  test('a backup on the phone itself does not quiet the reminders', () async {
    folder = FakeBackupFolder();
    store.config = AutoBackupConfig(
      enabled: true,
      folder: folder.info,
      installTag: 'k3x9',
    );

    expect(await runner().run(), isA<AutoBackupWritten>());
    expect(store.backedUpAt, isNull);
  });

  group('writes nothing', () {
    Future<AutoBackupSkip> skipped({bool asked = false}) async =>
        (await runner().run(asked: asked) as AutoBackupSkipped).reason;

    test('while it is off, paused, or has no folder', () async {
      for (final (config, reason) in [
        (const AutoBackupConfig(), AutoBackupSkip.off),
        (
          AutoBackupConfig(
            enabled: true,
            folder: folder.info,
            installTag: 'k3x9',
            paused: true,
          ),
          AutoBackupSkip.paused,
        ),
        (
          const AutoBackupConfig(enabled: true, installTag: 'k3x9'),
          AutoBackupSkip.noFolder,
        ),
      ]) {
        store.config = config;
        expect(await skipped(asked: true), reason);
      }
      expect(vault.reads, 0);
      expect(writes, isEmpty);
    });

    test('without Premium', () async {
      allowed = false;

      expect(await skipped(), AutoBackupSkip.noPremium);
      expect(vault.reads, 0);
    });

    test('while the user backs up or restores', () async {
      busy = true;

      expect(await skipped(), AutoBackupSkip.busy);
      expect(lock.held, isFalse);
      expect(writes, isEmpty);
    });

    test('while another run is at it', () async {
      lock.free = false;

      expect(await skipped(), AutoBackupSkip.busy);
      expect(writes, isEmpty);
    });

    test('twice on one day, unless asked for', () async {
      await runner().run();
      source.items = ['{"id":"a"}', '{"id":"b"}'];
      now = now.add(const Duration(hours: 3));

      expect(await skipped(), AutoBackupSkip.notDue);
      expect(await runner().run(asked: true), isA<AutoBackupWritten>());
      expect(folder.files, hasLength(2));
    });

    test('when the last backup already holds the data', () async {
      await runner().run();
      now = now.add(const Duration(days: 1));

      expect(await skipped(), AutoBackupSkip.unchanged);
      expect(await skipped(asked: true), AutoBackupSkip.unchanged);
      expect(folder.files, hasLength(1));
      expect(writes, hasLength(1));
      expect(store.state.lastSuccessAt, DateTime(2026, 12, 25, 10));
    });
  });

  test('the order the rows are read in changes nothing', () async {
    source.items = ['{"id":"a"}', '{"id":"b"}'];
    await runner().run();
    source.items = ['{"id":"b"}', '{"id":"a"}'];
    now = now.add(const Duration(days: 1));

    expect(await runner().run(), isA<AutoBackupSkipped>());
  });

  test('a new password or other options make a new backup', () async {
    await runner().run();

    now = now.add(const Duration(days: 1));
    vault.kept = Ok(_key(2));
    expect(await runner().run(), isA<AutoBackupWritten>());

    now = now.add(const Duration(days: 1));
    store.config = AutoBackupConfig(
      enabled: true,
      folder: folder.info,
      installTag: 'k3x9',
      keep: 5,
      thumbnailsOnly: true,
    );
    expect(await runner().run(), isA<AutoBackupWritten>());
    expect(folder.files, hasLength(3));
  });

  test('keeps the newest backups and leaves other files alone', () async {
    folder.files['holiday.jpg'] = 1;
    folder.files['SmartWarranty-20261201-101500-123456.swbackup'] = 1;
    folder.files[autoBackupFileName('zz00', DateTime(2026, 1, 1))] = 1;
    folder.files['${nameAt(DateTime(2026, 12, 1))}.part'] = 1;
    final days = [for (var i = 0; i < 3; i++) now.add(Duration(days: i))];

    for (final (i, day) in days.indexed) {
      now = day;
      source.items = ['{"id":"a","n":$i}'];
      await runner().run();
    }

    expect(folder.files.keys.toSet(), {
      'holiday.jpg',
      'SmartWarranty-20261201-101500-123456.swbackup',
      autoBackupFileName('zz00', DateTime(2026, 1, 1)),
      nameAt(days[1]),
      nameAt(days[2]),
    });
    expect(store.state.versions, 2);
  });

  test('an old backup that cannot be removed is still counted', () async {
    await runner().run();
    folder.stuck.add(nameAt(now));
    for (var i = 1; i <= 2; i++) {
      now = now.add(const Duration(days: 1));
      source.items = ['{"id":"a","n":$i}'];
      await runner().run();
    }

    expect(folder.files, hasLength(3));
    expect(store.state.versions, 3);
    expect(store.state.failingSince, isNull);
  });

  test(
    'a folder that cannot be listed afterwards still got its backup',
    () async {
      folder.listFailure = const UnknownFailure('no answer');

      final outcome = await runner().run() as AutoBackupWritten;

      expect(outcome.versions, 1);
      expect(store.state.lastSuccessAt, now);
    },
  );

  group('fails', () {
    Future<AutoBackupFailed> failed() async =>
        await runner().run() as AutoBackupFailed;

    test('for good when no key is kept', () async {
      vault.kept = const Ok(null);

      final outcome = await failed();

      expect(outcome.problem, AutoBackupProblem.keyLost);
      expect(store.state.problem, AutoBackupProblem.keyLost);
      expect(store.state.failingSince, now);
      expect(store.state.alertAt, now);
      expect(writes, isEmpty);
      expect(lock.held, isFalse);
    });

    test('for good when the kept key cannot be used', () async {
      vault.kept = const Err(KeyMissingFailure('unreadable'));

      expect((await failed()).problem, AutoBackupProblem.keyLost);
    });

    test('for now when the keystore does not answer', () async {
      vault.kept = const Err(CryptoFailure('keystore error'));

      expect((await failed()).problem, AutoBackupProblem.temporary);
      expect(store.state.alertAt, now.add(const Duration(days: 3)));
    });

    test('for now when the data cannot be read', () async {
      source.failure = const CryptoFailure('no DEK');

      expect((await failed()).problem, AutoBackupProblem.temporary);
      expect(writes, isEmpty);
    });

    test('for now when the backup cannot be written', () async {
      writeResult = () => const BackupFailed(StorageFullFailure('no room'));

      final outcome = await failed();

      expect(outcome.problem, AutoBackupProblem.temporary);
      expect(outcome.failure, isA<StorageFullFailure>());
      expect(store.state.detail, 'StorageFullFailure: no room');
      expect(folder.files, isEmpty);
    });

    test('for now when the writer stops without a word', () async {
      writeResult = () => null;

      expect((await failed()).problem, AutoBackupProblem.temporary);
    });

    test('for good when the folder was taken away', () async {
      folder.copyFailure = const PermissionDeniedFailure('taken away');

      expect((await failed()).problem, AutoBackupProblem.folderLost);
      expect(tempFiles(), isEmpty);
      expect(store.backedUpAt, isNull);
    });

    test('for now when the folder does not answer', () async {
      folder.copyFailure = const UnknownFailure('no answer');

      expect((await failed()).problem, AutoBackupProblem.temporary);
    });

    test('when the folder kept less than the whole file, which it then '
        'removes', () async {
      folder.keptBytes = 0;

      final outcome = await failed();

      expect(outcome.problem, AutoBackupProblem.temporary);
      expect(folder.files, isEmpty);
      expect(store.state.lastSuccessAt, isNull);
      expect(store.state.lastDigest, isEmpty);
      expect(tempFiles(), isEmpty);
    });

    test('when the folder gave the file another name', () async {
      folder.renamed = (name) => '$name (1)';

      expect((await failed()).problem, AutoBackupProblem.temporary);
      expect(folder.files, isEmpty);
    });

    test('and keeps the time of the first failure', () async {
      folder.copyFailure = const UnknownFailure('no answer');
      await failed();
      final first = now;
      now = now.add(const Duration(days: 2));

      await failed();

      expect(store.state.failingSince, first);
    });
  });

  test('a success ends the failures', () async {
    folder.copyFailure = const UnknownFailure('no answer');
    await runner().run();
    folder.copyFailure = null;
    now = now.add(const Duration(days: 1));

    expect(await runner().run(), isA<AutoBackupWritten>());
    expect(store.state.failingSince, isNull);
    expect(store.state.alertAt, isNull);
  });

  test('failures end too when nothing is left to write', () async {
    await runner().run();
    final written = store.state.lastSuccessAt;
    now = now.add(const Duration(days: 1));
    source.items = ['{"id":"a"}', '{"id":"b"}'];
    folder.copyFailure = const UnknownFailure('no answer');
    await runner().run();
    expect(store.state.failingSince, now);

    source.items = ['{"id":"a"}'];
    now = now.add(const Duration(days: 1));

    expect(
      (await runner().run() as AutoBackupSkipped).reason,
      AutoBackupSkip.unchanged,
    );
    expect(store.state.failingSince, isNull);
    expect(store.state.lastSuccessAt, written);
  });

  test('the lock is given back when a step throws', () async {
    final failing = AutoBackupRunner(
      store: store,
      vault: vault,
      folder: folder,
      source: source,
      write: (key, options) => throw StateError('no isolate'),
      allowed: () async => true,
      busy: () async => false,
      lock: lock,
      clock: () => now,
    );

    await expectLater(failing.run(), throwsStateError);
    expect(lock.held, isFalse);
  });
}
