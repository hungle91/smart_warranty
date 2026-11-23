import 'package:freezed_annotation/freezed_annotation.dart';

part 'reminder.freezed.dart';

enum ReminderType { warrantyAuto, repairWarranty, maintenance, custom }

enum ReminderStatus { open, done, dismissed }

const defaultReminderTimeOfDay = 540;

@freezed
abstract class Reminder with _$Reminder {
  const Reminder._();

  const factory Reminder({
    required String id,
    String? itemId,
    required ReminderType type,
    @Default('') String title,
    required int dueDate,
    @Default(defaultReminderTimeOfDay) int timeOfDay,
    @Default(0) int repeatDays,
    @Default(ReminderStatus.open) ReminderStatus status,
    int? snoozedUntil,
    int? lastNotifiedOn,
    required int notificationId,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _Reminder;

  bool get isOpen => status == ReminderStatus.open;
}

String warrantyReminderId(String itemId, int offset) =>
    'warranty:$itemId:$offset';

/// FNV-1a folded to 31 bits: stable across runs and a valid positive int32.
int stableNotificationId(String id) {
  var hash = 0x811c9dc5;
  for (final unit in id.codeUnits) {
    hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
  }
  return hash & 0x7fffffff;
}
