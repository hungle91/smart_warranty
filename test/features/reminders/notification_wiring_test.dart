import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/core/settings_store.dart';
import 'package:smart_warranty/features/reminders/domain/notification_ports.dart';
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
}
