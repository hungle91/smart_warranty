import 'dart:convert';

/// An iCalendar file (RFC 5545) with one all-day event on [day]. [uid] names
/// what the event is about (an item's cover, a maintenance plan): it is the
/// same on every export and the sequence grows with [stamp], so a calendar
/// that follows them replaces the event it already has.
String allDayEventIcs({
  required String uid,
  required String summary,
  required DateTime day,
  required int alarmDaysBefore,
  required DateTime stamp,
}) {
  final utc = stamp.toUtc();
  final text = _escape(summary);
  final lines = [
    'BEGIN:VCALENDAR',
    'VERSION:2.0',
    'PRODID:-//Xocami//Smart Warranty//EN',
    'BEGIN:VEVENT',
    'UID:$uid@smart-warranty',
    'DTSTAMP:${_date(utc)}T${_two(utc.hour)}${_two(utc.minute)}${_two(utc.second)}Z',
    'SEQUENCE:${utc.millisecondsSinceEpoch ~/ Duration.millisecondsPerMinute}',
    'DTSTART;VALUE=DATE:${_date(day)}',
    'DTEND;VALUE=DATE:${_date(DateTime(day.year, day.month, day.day + 1))}',
    'SUMMARY:$text',
    'TRANSP:TRANSPARENT',
    'BEGIN:VALARM',
    'ACTION:DISPLAY',
    'DESCRIPTION:$text',
    // An all-day event starts at midnight: on the day itself ring at 09:00.
    'TRIGGER:${alarmDaysBefore > 0 ? '-P${alarmDaysBefore}D' : 'PT9H'}',
    'END:VALARM',
    'END:VEVENT',
    'END:VCALENDAR',
  ];
  return [for (final l in lines) '${_fold(l)}\r\n'].join();
}

String _two(int n) => n.toString().padLeft(2, '0');

String _date(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}${_two(d.month)}${_two(d.day)}';

String _escape(String s) => s
    .replaceAll(r'\', r'\\')
    .replaceAll(';', r'\;')
    .replaceAll(',', r'\,')
    .replaceAll(RegExp(r'\r\n|\r|\n'), r'\n');

/// Lines are at most 75 octets; a continuation starts with a space.
String _fold(String line) {
  final out = StringBuffer();
  var room = 75;
  for (final rune in line.runes) {
    final char = String.fromCharCode(rune);
    final size = utf8.encode(char).length;
    if (size > room) {
      out.write('\r\n ');
      room = 74;
    }
    out.write(char);
    room -= size;
  }
  return out.toString();
}
