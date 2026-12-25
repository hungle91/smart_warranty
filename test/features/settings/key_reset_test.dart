import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:smart_warranty/features/backup/domain/auto_backup.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/core/settings_store.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/settings/application/key_reset.dart';

void main() {
  final now = DateTime.utc(2026, 11, 26, 9);
  late AppDatabase db;
  late Directory dir;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    dir = await Directory.systemTemp.createTemp('key_reset');
    final blob = Uint8List.fromList([1, 2, 3]);
    await db
        .into(db.items)
        .insert(
          ItemsCompanion.insert(
            id: 'i1',
            name: 'Washer',
            brand: const Value('Acme'),
            warrantyEnd: const Value(20000),
            serialEnc: Value(blob),
            serialHash: const Value('hash'),
            invoiceNoEnc: Value(blob),
            notesEnc: Value(blob),
            createdAt: 1,
            updatedAt: 2,
          ),
        );
    await db
        .into(db.attachments)
        .insert(
          AttachmentsCompanion.insert(
            id: 'a1',
            itemId: 'i1',
            kind: 'RECEIPT',
            mimeType: 'image/jpeg',
            fileName: 'r.jpg',
            blobPath: 'attachments/a1',
            sizeBytes: 3,
            sha256: 'x',
            source: 'CAMERA',
            createdAt: 1,
          ),
        );
    await db
        .into(db.serviceEvents)
        .insert(
          ServiceEventsCompanion.insert(
            id: 'c1',
            itemId: 'i1',
            type: 'CLAIM',
            eventDate: 20800,
            status: const Value('SUBMITTED'),
            descriptionEnc: Value(blob),
            referenceEnc: Value(blob),
            providerEnc: Value(blob),
            costMinor: const Value(350000),
            createdAt: 1,
            updatedAt: 2,
          ),
        );
    await db
        .into(db.settings)
        .insert(
          SettingsCompanion.insert(key: 'draft_item_new', value: 'secret'),
        );
    await db
        .into(db.settings)
        .insert(
          SettingsCompanion.insert(key: 'onboarding_done', value: 'true'),
        );
    for (final d in ['attachments', 'thumbs', 'staging']) {
      await File(p.join(dir.path, d, 'f')).create(recursive: true);
    }
  });
  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  KeyReset reset(Future<void> Function() replaceKey) =>
      KeyReset(db: db, dataDir: dir, replaceKey: replaceKey, clock: () => now);

  Future<void> expectCleared() async {
    final item = await db.select(db.items).getSingle();
    expect(item.name, 'Washer');
    expect(item.brand, 'Acme');
    expect(item.warrantyEnd, 20000);
    expect(item.updatedAt, 2);
    expect([
      item.serialEnc,
      item.serialHash,
      item.invoiceNoEnc,
      item.notesEnc,
    ], everyElement(isNull));
    expect(await db.select(db.attachments).get(), isEmpty);
    final claim = await db.select(db.serviceEvents).getSingle();
    expect(
      (claim.status, claim.eventDate, claim.descriptionEnc, claim.referenceEnc),
      ('SUBMITTED', 20800, null, null),
    );
    expect((claim.providerEnc, claim.costMinor), (null, 350000));
    final settings = await db.readSettings();
    expect(settings.containsKey('draft_item_new'), isFalse);
    expect(settings['onboarding_done'], 'true');
    expect(settings[keyResetAtKey], '${now.millisecondsSinceEpoch}');
    expect(settings[keyResetNoticeKey], 'true');
    for (final d in ['attachments', 'thumbs', 'staging']) {
      expect(Directory(p.join(dir.path, d)).existsSync(), isFalse, reason: d);
    }
  }

  test('keeps plain data, drops what the old key encrypted, then '
      'replaces the key last', () async {
    var replaced = 0;
    await reset(() async {
      await expectCleared();
      replaced++;
    })();
    expect(replaced, 1);
    await expectCleared();
  });

  test('pauses automatic backups, so the ones that still hold the files '
      'stay in the folder', () async {
    await SettingsStore(db).write(AutoBackupConfig.enabledKey, 'true');

    await reset(() async {})();

    final config = AutoBackupConfig.fromMap(await db.readSettings());
    expect((config.enabled, config.paused), (true, true));
  });

  test('leaves automatic backups that are off as they are', () async {
    await reset(() async {})();

    final settings = await db.readSettings();
    expect(settings.containsKey(AutoBackupConfig.pausedKey), isFalse);
  });

  test('a reset cut short before the new key can simply run again', () async {
    expect(await reset(() async => throw Exception('killed'))(), isA<Err>());
    var replaced = 0;
    expect(await reset(() async => replaced++)(), isA<Ok>());
    expect(replaced, 1);
    await expectCleared();
  });
}
