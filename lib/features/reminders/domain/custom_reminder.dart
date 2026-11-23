import 'reminder.dart';

const customTitleMax = 80;
const customRepeatMax = 365;

enum CustomReminderError {
  itemRequired,
  titleRequired,
  titleTooLong,
  dateRequired,
  dateInPast,
  repeatOutOfRange,
}

String customReminderId(String uuid) => 'custom:$uuid';

/// [dueDay] and [today] are epoch days. A date in the past is only refused
/// for a new reminder, so an old one can still be edited.
List<CustomReminderError> validateCustomReminder({
  required String? itemId,
  required String title,
  required int? dueDay,
  required int repeatDays,
  required int today,
  required bool isNew,
}) {
  final trimmed = title.trim();
  return [
    if (itemId == null || itemId.isEmpty) CustomReminderError.itemRequired,
    if (trimmed.isEmpty) CustomReminderError.titleRequired,
    if (trimmed.length > customTitleMax) CustomReminderError.titleTooLong,
    if (dueDay == null) CustomReminderError.dateRequired,
    if (dueDay != null && isNew && dueDay < today)
      CustomReminderError.dateInPast,
    if (repeatDays < 0 || repeatDays > customRepeatMax)
      CustomReminderError.repeatOutOfRange,
  ];
}

Reminder newCustomReminder({
  required String id,
  required String itemId,
  required String title,
  required int dueDay,
  required int timeOfDay,
  required int repeatDays,
  required DateTime now,
}) => Reminder(
  id: id,
  itemId: itemId,
  type: ReminderType.custom,
  title: title.trim(),
  dueDate: dueDay,
  timeOfDay: timeOfDay,
  repeatDays: repeatDays,
  notificationId: stableNotificationId(id),
  createdAt: now,
  updatedAt: now,
);
