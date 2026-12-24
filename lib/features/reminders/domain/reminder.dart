import 'package:freezed_annotation/freezed_annotation.dart';

part 'reminder.freezed.dart';

enum ReminderType {
  warrantyAuto,
  repairWarranty,
  maintenance,
  custom,
  returnAuto,
}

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

  /// Made by the user, not derived from a warranty: the planner never touches
  /// it, and only the user deletes it.
  bool get isUserMade =>
      type == ReminderType.custom || type == ReminderType.maintenance;
}

String customReminderId(String uuid) => 'custom:$uuid';

String maintenanceReminderId(String uuid) => 'maintenance:$uuid';

/// Id of the service event that finishing a `MAINTENANCE` reminder records.
String maintenanceEventIdOf(Reminder r) =>
    r.id.substring(r.id.indexOf(':') + 1);

String warrantyReminderId(String itemId, int offset) =>
    'warranty:$itemId:$offset';

/// Days before the end of a return window that get a reminder.
const returnReminderOffsets = [3, 1, 0];

String returnReminderId(String coverageId, int offset) =>
    'return:$coverageId:$offset';

/// Days before the end of a repair's own warranty that get a reminder.
const repairReminderOffsets = [7, 0];

String repairReminderId(String repairId, int offset) =>
    'repair:$repairId:$offset';

/// The repair a `REPAIR_WARRANTY` reminder belongs to.
String repairIdOf(Reminder r) =>
    r.id.substring(r.id.indexOf(':') + 1, r.id.lastIndexOf(':'));

int _offsetOf(Reminder r) =>
    int.tryParse(r.id.substring(r.id.lastIndexOf(':') + 1)) ?? 0;

/// Epoch day the return window of a `RETURN_AUTO` reminder closes.
int returnEndOf(Reminder r) => r.dueDate + _offsetOf(r);

/// Epoch day the repair warranty of a `REPAIR_WARRANTY` reminder ends.
int repairWarrantyEndOf(Reminder r) => r.dueDate + _offsetOf(r);

/// FNV-1a folded to 31 bits: stable across runs and a valid positive int32.
int stableNotificationId(String id) {
  var hash = 0x811c9dc5;
  for (final unit in id.codeUnits) {
    hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
  }
  return hash & 0x7fffffff;
}
