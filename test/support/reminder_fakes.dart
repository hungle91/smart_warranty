import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:smart_warranty/features/reminders/domain/notification_plan.dart';
import 'package:smart_warranty/features/reminders/domain/notification_ports.dart';
import 'package:smart_warranty/features/reminders/domain/reminder.dart';
import 'package:smart_warranty/features/reminders/providers.dart';

class FakeReminderStore implements ReminderStore {
  FakeReminderStore([List<ScheduledReminder> reminders = const []])
    : _reminders = [...reminders];

  final List<ScheduledReminder> _reminders;
  final _changes = StreamController<void>.broadcast();
  int saves = 0;

  List<ScheduledReminder> get all => List.unmodifiable(_reminders);

  ScheduledReminder byId(String id) =>
      _reminders.firstWhere((r) => r.reminder.id == id);

  @override
  Future<ScheduledReminder?> find(String reminderId) async =>
      _reminders.where((r) => r.reminder.id == reminderId).firstOrNull;

  @override
  Future<void> save(Reminder reminder) async {
    saves++;
    final i = _reminders.indexWhere((r) => r.reminder.id == reminder.id);
    if (i < 0) return;
    final old = _reminders[i];
    _reminders[i] = ScheduledReminder(
      reminder: reminder,
      itemName: old.itemName,
      warrantyEnd: old.warrantyEnd,
    );
    _changes.add(null);
  }

  @override
  Stream<List<ScheduledReminder>> watchReminders() async* {
    yield all;
    await for (final _ in _changes.stream) {
      yield all;
    }
  }
}

List<Override> reminderOverrides(
  FakeReminderStore store, {
  Future<void> Function()? reschedule,
}) => [
  reminderStoreProvider.overrideWithValue(store),
  rescheduleNotificationsProvider.overrideWithValue(reschedule ?? () async {}),
];
