import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/features/backup/data/drift_backup_reminder_source.dart';
import 'package:smart_warranty/features/backup/domain/backup_reminder.dart';
import 'package:smart_warranty/features/backup/domain/password_strength.dart';

void main() {
  group('password strength', () {
    test('under 8 characters is weak whatever it holds', () {
      expect(passwordStrength('Aa1!Aa1'), PasswordStrength.weak);
    });

    test('8 or more characters of one kind is weak, two kinds is fair', () {
      expect(passwordStrength('abcdefgh'), PasswordStrength.weak);
      expect(passwordStrength('abcdefg1'), PasswordStrength.fair);
      expect(passwordStrength('Abcdefg1'), PasswordStrength.fair);
    });

    test('12 characters over three kinds is strong', () {
      expect(passwordStrength('Abcdefghijk1'), PasswordStrength.strong);
    });
  });

  group('backup banner', () {
    final now = DateTime.utc(2026, 6, 15);
    DateTime ago(int days) => now.subtract(Duration(days: days));

    bool show({
      int items = 5,
      DateTime? last,
      DateTime? oldest,
      DateTime? dismissed,
    }) => shouldShowBackupBanner(
      items: items,
      now: now,
      lastBackupAt: last,
      oldestItemAt: oldest,
      dismissedAt: dismissed,
    );

    test('5 items and the last backup 31 days ago shows it', () {
      expect(show(last: ago(31)), isTrue);
      expect(show(last: ago(30)), isFalse);
    });

    test('4 items never show it', () {
      expect(show(items: 4, last: ago(90)), isFalse);
    });

    test('never backed up counts from the oldest item', () {
      expect(show(oldest: ago(10)), isFalse);
      expect(show(oldest: ago(45)), isTrue);
      expect(show(), isFalse);
    });

    test('a dismissal hides it for 30 days', () {
      expect(show(last: ago(90), dismissed: ago(5)), isFalse);
      expect(show(last: ago(90), dismissed: ago(31)), isTrue);
    });
  });

  test('the reminder source counts live items and finds the oldest', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final source = DriftBackupReminderSource(db);
    expect((await source.liveItems()).items, 0);
    expect((await source.liveItems()).oldest, isNull);

    Future<void> add(String id, int createdAt, {int? deletedAt}) => db
        .into(db.items)
        .insert(
          ItemsCompanion.insert(
            id: id,
            name: id,
            createdAt: createdAt,
            updatedAt: createdAt,
            deletedAt: Value(deletedAt),
          ),
        );
    await add('a', 3000);
    await add('b', 2000);
    await add('gone', 1000, deletedAt: 5000);
    final stats = await source.liveItems();
    expect(stats.items, 2);
    expect(
      stats.oldest,
      DateTime.fromMillisecondsSinceEpoch(2000, isUtc: true),
    );
  });
}
