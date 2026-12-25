import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/core/entitlements/entitlement_cache_store.dart';
import 'package:smart_warranty/core/entitlements/purchases_gateway.dart';
import 'package:smart_warranty/core/files/temp_dirs.dart';
import 'package:smart_warranty/core/settings_store.dart';
import 'package:smart_warranty/features/backup/auto_backup_wiring.dart';
import 'package:smart_warranty/features/backup/data/settings_auto_backup_store.dart';
import 'package:smart_warranty/features/backup/data/file_auto_backup_lock.dart';
import 'package:smart_warranty/features/backup/domain/auto_backup.dart';
import 'package:smart_warranty/features/backup/domain/backup.dart';
import 'package:smart_warranty/features/backup/domain/backup_folder.dart';

void main() {
  late Directory tmp;

  setUp(() async => tmp = await Directory.systemTemp.createTemp('auto_data'));
  tearDown(() => tmp.delete(recursive: true));

  group('store', () {
    late AppDatabase db;
    late SettingsAutoBackupStore store;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      store = SettingsAutoBackupStore(SettingsStore(db));
    });

    test('a new database has automatic backups off', () async {
      final (:config, :state) = await store.read();

      expect(config.enabled, isFalse);
      expect(state.lastSuccessAt, isNull);
    });

    test('config and state read back, each leaving the other alone', () async {
      const config = AutoBackupConfig(
        enabled: true,
        folder: BackupFolderInfo(
          token: 'content://tree/1',
          name: 'Backups',
          place: BackupPlace.app,
        ),
        frequency: AutoBackupFrequency.weekly,
        keep: 5,
        installTag: 'k3x9',
      );
      final at = DateTime.utc(2026, 12, 25, 10);
      await store.writeConfig(config);
      await store.writeState(
        const AutoBackupState().succeeded(
          at: at,
          digest: 'abc',
          bytes: 1234,
          versions: 2,
        ),
      );
      await store.writeConfig(config);

      final back = await store.read();

      expect(back.config.folder!.token, 'content://tree/1');
      expect(back.config.folder!.place, BackupPlace.app);
      expect(back.config.frequency, AutoBackupFrequency.weekly);
      expect((back.config.keep, back.config.installTag), (5, 'k3x9'));
      expect(back.state.lastSuccessAt, at);
      expect((back.state.lastDigest, back.state.versions), ('abc', 2));
    });

    test('a backup that counts is what the reminders look at', () async {
      final at = DateTime(2026, 12, 25, 10);

      await store.markBackedUp(at);

      final settings = await db.readSettings();
      expect(DateTime.parse(settings[backupLastAtKey]!), at.toUtc());
    });
  });

  group('lock', () {
    late File file;

    setUp(() => file = File(p.join(tmp.path, 'run.lock')));

    // Long enough for file times that only count whole seconds.
    FileAutoBackupLock lock() => FileAutoBackupLock(
      file,
      DateTime.now,
      beat: const Duration(milliseconds: 200),
      staleAfter: const Duration(seconds: 2),
    );

    test('one run at a time', () async {
      final first = lock();
      final second = lock();

      expect(await first.take(), isTrue);
      expect(await second.take(), isFalse);
      await second.release();
      expect(file.existsSync(), isTrue);
      await first.release();
      expect(await second.take(), isTrue);
      await second.release();
    });

    test('a run that is still going keeps it, however long it takes', () async {
      final running = lock();
      expect(await running.take(), isTrue);

      await Future<void>.delayed(const Duration(seconds: 3));

      expect(await lock().take(), isFalse);
      await running.release();
      expect(file.existsSync(), isFalse);
    });

    test('a run that was killed stops holding the next one back', () async {
      // What a killed run leaves: the file, and nobody touching it.
      file.createSync();
      expect(await lock().take(), isFalse);

      file.setLastModifiedSync(
        DateTime.now().subtract(const Duration(seconds: 3)),
      );
      final next = lock();
      expect(await next.take(), isTrue);
      await next.release();
    });
  });

  group('a backup or restore of the user', () {
    late TempDirs temp;

    setUp(() => temp = TempDirs(tmp));

    test('is not running in an empty cache', () async {
      expect(await userBackupOrRestoreRunning(temp), isFalse);
    });

    test('is running while a backup is being written', () async {
      File(p.join(temp.backups.path, 'a.swbackup')).createSync(recursive: true);
      expect(await userBackupOrRestoreRunning(temp), isFalse);

      File(p.join(temp.backups.path, 'b.swbackup.part')).createSync();
      expect(await userBackupOrRestoreRunning(temp), isTrue);
    });

    test('is running while a restore holds its archive', () async {
      File(p.join(temp.restore.path, 'x.zip')).createSync(recursive: true);

      expect(await userBackupOrRestoreRunning(temp), isTrue);
    });
  });

  group('who may have automatic backups', () {
    late AppDatabase db;
    final now = DateTime.utc(2026, 12, 25);

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
    });

    Future<bool> allowed({DateTime? premiumUntil, bool lapsed = false}) async {
      final cache = EntitlementCacheStore(
        db,
        () => now.subtract(const Duration(days: 90)),
      );
      if (premiumUntil != null) {
        await cache.write(
          PremiumSnapshot(isPremium: true, expiresAt: premiumUntil),
        );
        if (lapsed) await cache.write(const PremiumSnapshot(isPremium: false));
      }
      return autoBackupAllowed(db, () => now);
    }

    test('nobody before the first answer of the store', () async {
      expect(await allowed(), isFalse);
    });

    test('Premium', () async {
      expect(
        await allowed(premiumUntil: now.add(const Duration(days: 20))),
        isTrue,
      );
    });

    test('for 30 days after Premium ended, and no longer', () async {
      expect(
        await allowed(
          premiumUntil: now.subtract(const Duration(days: 29)),
          lapsed: true,
        ),
        isTrue,
      );
      expect(
        await allowed(
          premiumUntil: now.subtract(const Duration(days: 31)),
          lapsed: true,
        ),
        isFalse,
      );
    });
  });
}
