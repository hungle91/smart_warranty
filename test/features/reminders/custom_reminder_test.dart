import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/reminders/domain/custom_reminder.dart';

void main() {
  List<CustomReminderError> check({
    String? itemId = 'i',
    String title = 'Clean the filter',
    int? dueDay = 100,
    int repeat = 0,
    int today = 100,
    bool isNew = true,
  }) => validateCustomReminder(
    itemId: itemId,
    title: title,
    dueDay: dueDay,
    repeatDays: repeat,
    today: today,
    isNew: isNew,
  );

  test('a complete reminder is valid', () {
    expect(check(), isEmpty);
    expect(check(repeat: 90), isEmpty);
  });

  test('the item, the title and the date are required', () {
    expect(check(itemId: null), [CustomReminderError.itemRequired]);
    expect(check(title: '   '), [CustomReminderError.titleRequired]);
    expect(check(dueDay: null), [CustomReminderError.dateRequired]);
  });

  test('the title is limited to 80 characters', () {
    expect(check(title: 'a' * 80), isEmpty);
    expect(check(title: 'a' * 81), [CustomReminderError.titleTooLong]);
  });

  test('a new reminder cannot be in the past but an old one can be edited', () {
    expect(check(dueDay: 99), [CustomReminderError.dateInPast]);
    expect(check(dueDay: 99, isNew: false), isEmpty);
  });

  test('the repeat interval stays between 1 and 365 days', () {
    expect(check(repeat: 365), isEmpty);
    expect(check(repeat: 366), [CustomReminderError.repeatOutOfRange]);
    expect(check(repeat: -1), [CustomReminderError.repeatOutOfRange]);
  });
}
