import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/core/settings_store.dart';
import 'package:smart_warranty/features/backup/data/settings_auto_backup_store.dart';
import 'package:smart_warranty/features/backup/domain/auto_backup.dart';
import 'package:smart_warranty/features/backup/domain/backup.dart';
import 'package:smart_warranty/features/backup/domain/backup_folder.dart';
import 'package:smart_warranty/features/items/domain/dates.dart';
import 'package:smart_warranty/features/reminders/application/arb_notification_texts.dart';
import 'package:smart_warranty/features/reminders/domain/notification_plan.dart';
import 'package:smart_warranty/features/reminders/domain/notification_ports.dart';
import 'package:smart_warranty/features/reminders/domain/reminder_settings.dart';
import 'package:smart_warranty/features/reminders/notification_wiring.dart';

class _Gateway implements NotificationGateway {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
  });

  test('notifications keep item names while App Lock is off', () async {
    final scheduler = buildNotificationScheduler(db, gateway: _Gateway());
    expect(await scheduler.hideItemName(), isFalse);
  });

  test(
    'turning App Lock on hides item names, turning it off shows them',
    () async {
      final scheduler = buildNotificationScheduler(db, gateway: _Gateway());
      final store = SettingsStore(db);
      await store.write(appLockEnabledKey, 'true');
      expect(await scheduler.hideItemName(), isTrue);
      await store.write(appLockEnabledKey, 'false');
      expect(await scheduler.hideItemName(), isFalse);
    },
  );

  group('monthly digest', () {
    final now = DateTime(2026, 6, 15, 10);
    late NotificationTexts texts;

    setUp(() async {
      texts = await loadNotificationTexts(() async => {'locale': 'en'});
    });

    Future<void> addItem(String id, {DateTime? end}) => db
        .into(db.items)
        .insert(
          ItemsCompanion.insert(
            id: id,
            name: id,
            createdAt: DateTime(2026).millisecondsSinceEpoch,
            updatedAt: 1,
            coverageEnd: Value(end == null ? null : toEpochDay(end)),
          ),
        );

    Future<PlannedNotification?> digest() =>
        plannedDigest(db, now, texts, pending: false, fired: false);

    test('is left out for a month with nothing to report', () async {
      expect(await digest(), isNull);
    });

    test('counts the 60 days after the 1st and the incomplete items', () async {
      await addItem('before', end: DateTime.utc(2026, 6, 30));
      await addItem('first', end: DateTime.utc(2026, 7, 1));
      await addItem('last', end: DateTime.utc(2026, 8, 30));
      await addItem('after', end: DateTime.utc(2026, 8, 31));
      final planned = (await digest())!;
      expect(planned.fireAt, DateTime(2026, 7, 1, 9));
      expect(planned.lines, [
        '2 warranties end in the next 60 days',
        '4 items have incomplete records',
      ]);
      expect(planned.payload, 'sw://home');
      expect(planned.channel, NotificationChannelKind.digest);
    });

    test('names an overdue backup only next to something else', () async {
      for (var i = 0; i < 5; i++) {
        await addItem('i$i');
      }
      expect((await digest())!.lines.last, 'No backup for more than 30 days');
      await SettingsStore(db)
          .write(backupLastAtKey, '2026-06-14T00:00:00.000Z');
      expect((await digest())!.lines, isEmpty);
      expect((await digest())!.body, '5 items have incomplete records');
    });

    test('follows its own switch and the global one', () async {
      await addItem('a');
      final store = SettingsStore(db);
      await store.write(ReminderSettings.digestKey, '0');
      expect(await digest(), isNull);
      await store.write(ReminderSettings.digestKey, '1');
      expect(await digest(), isNotNull);
      await store.write(ReminderSettings.enabledKey, '0');
      expect(await digest(), isNull);
    });
  });

  group('the reminder to back up', () {
    final now = DateTime(2026, 6, 15, 9);
    late NotificationTexts texts;

    setUp(() async {
      texts = await loadNotificationTexts(() async => {'locale': 'en'});
      for (var i = 0; i < 5; i++) {
        await db
            .into(db.items)
            .insert(
              ItemsCompanion.insert(
                id: 'item-$i',
                name: 'item-$i',
                createdAt: DateTime(2026).millisecondsSinceEpoch,
                updatedAt: 1,
              ),
            );
      }
    });

    Future<void> automatic(BackupPlace place) =>
        SettingsAutoBackupStore(SettingsStore(db)).writeConfig(
          AutoBackupConfig(
            enabled: true,
            folder: BackupFolderInfo(token: 't', name: 'B', place: place),
            installTag: 'k3x9',
          ),
        );

    test('says the usual with no automatic backups', () async {
      final reminder = (await plannedBackupReminder(db, now, texts))!;

      expect(reminder.body, contains('It has been over 30 days'));
    });

    test('says why it still comes when they are kept on the phone', () async {
      await automatic(BackupPlace.device);

      final reminder = (await plannedBackupReminder(db, now, texts))!;

      expect(
        reminder.body,
        'Automatic backups are saved on this phone. Save one more backup '
        'somewhere else.',
      );
    });

    test('says the usual when they are kept elsewhere', () async {
      await automatic(BackupPlace.removable);

      final reminder = (await plannedBackupReminder(db, now, texts))!;

      expect(reminder.body, contains('It has been over 30 days'));
    });
  });

  group('the notice of failing automatic backups', () {
    final since = DateTime(2026, 6, 10, 8);
    late NotificationTexts texts;

    setUp(() async {
      texts = await loadNotificationTexts(() async => {'locale': 'en'});
    });

    Future<void> note(AutoBackupProblem? problem, {bool enabled = true}) async {
      final store = SettingsAutoBackupStore(SettingsStore(db));
      await store.writeConfig(AutoBackupConfig(enabled: enabled));
      await store.writeState(
        problem == null
            ? const AutoBackupState()
            : const AutoBackupState().failed(at: since, problem: problem),
      );
    }

    test('is not planned while all is well, or when they are off', () async {
      expect(await plannedAutoBackupAlert(db, texts), isNull);
      await note(null);
      expect(await plannedAutoBackupAlert(db, texts), isNull);
      await note(AutoBackupProblem.folderLost, enabled: false);
      expect(await plannedAutoBackupAlert(db, texts), isNull);
    });

    test('comes at once when the user has to act', () async {
      await note(AutoBackupProblem.folderLost);

      final alert = (await plannedAutoBackupAlert(db, texts))!;

      expect(alert.fireAt, since);
      expect(alert.title, 'Automatic backup is not working');
      expect(alert.body, contains('choose the backup folder again'));
      expect(alert.payload, 'sw://backup/auto');
      expect(alert.channel, NotificationChannelKind.backup);
    });

    test('comes after three days when it may pass', () async {
      await note(AutoBackupProblem.temporary);

      final alert = (await plannedAutoBackupAlert(db, texts))!;

      expect(alert.fireAt, since.add(const Duration(days: 3)));
      expect(alert.body, contains('for 3 days'));
    });

    test('does not follow the reminder switch', () async {
      await SettingsStore(db).write(ReminderSettings.enabledKey, '0');
      await note(AutoBackupProblem.keyLost);

      expect(await plannedAutoBackupAlert(db, texts), isNotNull);
    });
  });

  test('an item is covered through the last day of its coverage', () async {
    final now = DateTime(2026, 12, 24, 9);
    final today = toEpochDay(now);
    for (final (id, end) in [
      ('last-day', today),
      ('over', today - 1),
      ('none', null),
    ]) {
      await db
          .into(db.items)
          .insert(
            ItemsCompanion.insert(
              id: id,
              name: id,
              coverageEnd: Value(end),
              createdAt: 0,
              updatedAt: 0,
            ),
          );
    }
    expect(await itemIsCovered(db, 'last-day', now), isTrue);
    expect(await itemIsCovered(db, 'over', now), isFalse);
    expect(await itemIsCovered(db, 'none', now), isFalse);
  });
}
