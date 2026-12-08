import 'package:logging/logging.dart';
import 'package:timezone/timezone.dart' as tz;

final _log = Logger('LocalLocation');

/// The time zone reminders are scheduled in. A phone set by hand may report
/// an id the timezone database lacks (e.g. `GMT+07:00`); then the phone's
/// current [offset] is used as a fixed zone. Its name carries the offset, so
/// an offset change (a DST switch included) reschedules everything on the
/// next scheduling run; until then reminders keep the old offset.
tz.Location resolveLocalLocation(String? id, Duration offset) {
  if (id != null) {
    try {
      return tz.getLocation(id);
    } on tz.LocationNotFoundException {
      // Not in the bundled database: a hand-set or newer zone.
    }
  }
  final sign = offset.isNegative ? '-' : '+';
  final minutes = offset.inMinutes.abs();
  final hh = (minutes ~/ 60).toString().padLeft(2, '0');
  final mm = (minutes % 60).toString().padLeft(2, '0');
  final name = 'UTC$sign$hh:$mm';
  _log.warning('time zone "$id" not found, using $name');
  return tz.Location(name, [tz.minTime], [0], [
    tz.TimeZone(offset, isDst: false, abbreviation: name),
  ]);
}
