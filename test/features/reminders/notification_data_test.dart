import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/features/reminders/application/arb_notification_texts.dart';
import 'package:smart_warranty/features/reminders/data/drift_reminder_source.dart';
import 'package:smart_warranty/features/reminders/data/settings_schedule_ledger.dart';
import 'package:smart_warranty/features/reminders/domain/notification_plan.dart';
import 'package:flutter/widgets.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> addItem(String id, String name, {int? deletedAt}) =>
      db.customStatement(
        'INSERT INTO items (id, name, warranty_end, coverage_end, created_at, '
        "updated_at, deleted_at) VALUES ('$id', '$name', 15000, 20000, 1, 1, "
        '${deletedAt ?? 'NULL'})',
      );

  Future<void> addReminder(String id, String itemId, String status) =>
      db.customStatement(
        'INSERT INTO reminders (id, item_id, type, due_date, status, '
        "notification_id, created_at, updated_at) VALUES ('$id', '$itemId', "
        "'WARRANTY_AUTO', 19990, '$status', 1, 1, 1)",
      );

  test('the source returns open reminders with the item name', () async {
    await addItem('a', 'Tủ lạnh');
    await addItem('b', 'Gone', deletedAt: 5);
    await addReminder('r1', 'a', 'OPEN');
    await addReminder('r2', 'a', 'DONE');
    await addReminder('r3', 'b', 'OPEN');
    final result = await DriftReminderSource(db).openReminders();
    expect(result.map((r) => r.reminder.id), ['r1']);
    expect(result.single.itemName, 'Tủ lạnh');
    expect(result.single.warrantyEnd, 20000);
  });

  test('the ledger round-trips and survives garbage', () async {
    final ledger = SettingsScheduleLedger(db);
    expect(await ledger.read(), isEmpty);
    await ledger.write({1: 'a', 2: 'b'});
    expect(await ledger.read(), {1: 'a', 2: 'b'});
    await db.customStatement(
      "UPDATE settings SET value = 'oops' WHERE key = 'notif_scheduled'",
    );
    expect(await ledger.read(), isEmpty);
  });

  test('texts follow the stored language', () async {
    final vi = ArbNotificationTexts(
      lookupAppLocalizations(const Locale('vi')),
      'vi',
    );
    expect(vi.warrantyTitle(7), 'Còn 7 ngày bảo hành');
    expect(vi.groupTitle(3), '3 bảo hành sắp hết hạn');
    expect(vi.warrantyTitle(0), 'Hôm nay là ngày cuối bảo hành');
    expect(vi.hiddenBody(), 'Một bảo hành sắp hết hạn. Mở ứng dụng để xem.');
    final en = ArbNotificationTexts(
      lookupAppLocalizations(const Locale('en')),
      'en',
    );
    expect(en.warrantyTitle(30), 'Warranty ending soon');
    expect(en.channelName(NotificationChannelKind.custom), 'Custom reminders');
  });

  test(
    'custom reminders follow their item through delete and restore',
    () async {
      await addItem('a', 'Tủ lạnh');
      await db.customStatement(
        'INSERT INTO reminders (id, item_id, type, title, due_date, status, '
        "notification_id, created_at, updated_at) VALUES ('custom:r1', 'a', "
        "'CUSTOM', 'Clean', 19990, 'OPEN', 1, 1, 1)",
      );
      final source = DriftReminderSource(db);
      expect((await source.openReminders()).map((r) => r.reminder.id), [
        'custom:r1',
      ]);
      await db.customStatement(
        "UPDATE items SET deleted_at = 5 WHERE id = 'a'",
      );
      expect(await source.openReminders(), isEmpty);
      await db.customStatement(
        "UPDATE items SET deleted_at = NULL WHERE id = 'a'",
      );
      expect((await source.openReminders()).length, 1);
    },
  );
}
