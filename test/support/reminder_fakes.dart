import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:smart_warranty/features/reminders/domain/notification_permission.dart';
import 'package:smart_warranty/features/reminders/domain/notification_plan.dart';
import 'package:smart_warranty/features/reminders/domain/notification_ports.dart';
import 'package:smart_warranty/features/reminders/domain/reminder.dart';
import 'package:smart_warranty/features/reminders/domain/reminder_actions.dart';
import 'package:smart_warranty/features/reminders/providers.dart';

class FakeReminderStore implements ReminderStore {
  FakeReminderStore([List<ScheduledReminder> reminders = const []])
    : _reminders = [...reminders];

  final List<ScheduledReminder> _reminders;

  /// Names for reminders saved for an item the fake has not seen yet.
  final Map<String?, String> itemNames = {};
  final _changes = StreamController<void>.broadcast();
  int saves = 0;

  /// Makes [save] throw, as the database does when it is busy or full.
  bool failSaves = false;

  List<ScheduledReminder> get all => List.unmodifiable(_reminders);

  ScheduledReminder byId(String id) =>
      _reminders.firstWhere((r) => r.reminder.id == id);

  @override
  Future<ScheduledReminder?> find(String reminderId) async =>
      _reminders.where((r) => r.reminder.id == reminderId).firstOrNull;

  @override
  Future<void> complete(CompletionOutcome outcome) async {
    await save(outcome.closed);
    if (outcome.next case final next?) await save(next);
  }

  @override
  Future<void> reopen(Reminder previous, {String? nextId}) async {
    await save(previous);
    if (nextId != null) await delete(nextId);
  }

  @override
  Future<void> delete(String reminderId) async {
    _reminders.removeWhere((r) => r.reminder.id == reminderId);
    _changes.add(null);
  }

  /// Adds a reminder the way the database would for a new row.
  Future<void> add(ScheduledReminder reminder) async {
    _reminders.add(reminder);
    _changes.add(null);
  }

  @override
  Future<void> save(Reminder reminder) async {
    saves++;
    if (failSaves) throw StateError('database is locked');
    final i = _reminders.indexWhere((r) => r.reminder.id == reminder.id);
    final old = i < 0 ? null : _reminders[i];
    final next = ScheduledReminder(
      reminder: reminder,
      itemName: old?.itemName ?? itemNames[reminder.itemId] ?? '',
      warrantyEnd: old?.warrantyEnd,
    );
    if (i < 0) {
      _reminders.add(next);
    } else {
      _reminders[i] = next;
    }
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

class FakeNotificationPermission implements NotificationPermission {
  FakeNotificationPermission(this.enabled);

  final bool? enabled;

  @override
  Future<bool?> isEnabled() async => enabled;

  @override
  Future<bool> request() async => enabled ?? false;

  @override
  Future<void> openSettings() async {}
}
