import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/core/entitlements/ocr_quota_counter.dart';
import 'package:smart_warranty/core/settings_store.dart';

class _FlakyStore extends SettingsStore {
  _FlakyStore(super.db);

  var failNextWrite = false;

  @override
  Future<void> write(String key, String value) async {
    if (failNextWrite) {
      failNextWrite = false;
      throw StateError('disk');
    }
    return super.write(key, value);
  }
}

void main() {
  late AppDatabase db;
  late DateTime now;
  late OcrQuotaCounter counter;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    now = DateTime(2026, 11, 20, 9);
    counter = OcrQuotaCounter(SettingsStore(db), () => now);
  });

  test('starts at zero', () async {
    expect(await counter.used(), 0);
  });

  test('counts each recorded use', () async {
    await counter.recordUse(filled: true);
    await counter.recordUse(filled: true);
    expect(await counter.used(), 2);
  });

  test('a scan that filled no field is not charged', () async {
    await counter.recordUse(filled: false);
    expect(await counter.used(), 0);
  });

  test('overlapping scans are all counted', () async {
    await Future.wait([
      for (var i = 0; i < 5; i++) counter.recordUse(filled: true),
    ]);
    expect(await counter.used(), 5);
  });

  test('a failed write does not stop later scans being counted', () async {
    final flaky = _FlakyStore(db);
    final c = OcrQuotaCounter(flaky, () => now);
    flaky.failNextWrite = true;
    await expectLater(c.recordUse(filled: true), throwsStateError);
    await c.recordUse(filled: true);
    expect(await c.used(), 1);
  });

  test('a new calendar month starts again from zero', () async {
    await counter.recordUse(filled: true);
    now = DateTime(2026, 12, 1, 0, 5);
    expect(await counter.used(), 0);
    await counter.recordUse(filled: true);
    expect(await counter.used(), 1);
  });

  test('the last minute of the month still counts to that month', () async {
    now = DateTime(2026, 11, 30, 23, 59);
    await counter.recordUse(filled: true);
    expect(await counter.used(), 1);
  });

  test('a corrupt stored count reads as zero', () async {
    final store = SettingsStore(db);
    await store.write(OcrQuotaCounter.usesKey, 'x');
    await store.write(OcrQuotaCounter.monthKey, '2026-11');
    expect(await counter.used(), 0);
  });
}
