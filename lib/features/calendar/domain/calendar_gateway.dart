/// Hands an event to the calendar app the user has; needs no calendar
/// permission, as the user saves the event there.
///
/// Native contract: channel `com.xocami.smart_warranty/calendar`, method
/// `insertAllDayEvent` with `title` (string) and `day` (milliseconds since the
/// epoch of that day's midnight in UTC, as calendars store all-day events).
/// It answers true once an editor for the new event is open and false when
/// the device has no app for it. Android: `Intent.ACTION_INSERT` on
/// `CalendarContract.Events`. iOS: `EKEventEditViewController`, or leave the
/// channel out and the `.ics` file is shared instead.
abstract interface class CalendarGateway {
  Future<bool> insertAllDayEvent({
    required String title,
    required DateTime day,
  });
}
