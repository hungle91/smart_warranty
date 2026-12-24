import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/calendar/domain/ics.dart';

void main() {
  const id = '0f8fad5b-d9cb-469f-a165-70867728950e';
  final stamp = DateTime.utc(2026, 12, 24, 8, 30, 5);

  String build({
    String summary = 'Fridge warranty ends',
    int alarmDaysBefore = 30,
    DateTime? at,
  }) => warrantyEndIcs(
    itemId: id,
    summary: summary,
    day: DateTime(2027, 12, 31),
    alarmDaysBefore: alarmDaysBefore,
    stamp: at ?? stamp,
  );

  test('one all-day event on the last day of cover', () {
    expect(
      build(),
      [
        'BEGIN:VCALENDAR',
        'VERSION:2.0',
        'PRODID:-//Xocami//Smart Warranty//EN',
        'BEGIN:VEVENT',
        'UID:$id@smart-warranty',
        'DTSTAMP:20261224T083005Z',
        'SEQUENCE:29968350',
        'DTSTART;VALUE=DATE:20271231',
        'DTEND;VALUE=DATE:20280101',
        'SUMMARY:Fridge warranty ends',
        'TRANSP:TRANSPARENT',
        'BEGIN:VALARM',
        'ACTION:DISPLAY',
        'DESCRIPTION:Fridge warranty ends',
        'TRIGGER:-P30D',
        'END:VALARM',
        'END:VEVENT',
        'END:VCALENDAR',
        '',
      ].join('\r\n'),
    );
  });

  test('a later export of the same item supersedes the earlier one', () {
    int sequence(String ics) => int.parse(
      ics
          .split('\r\n')
          .firstWhere((l) => l.startsWith('SEQUENCE:'))
          .substring(9),
    );
    final later = build(at: stamp.add(const Duration(minutes: 1)));
    expect(later, contains('UID:$id@smart-warranty'));
    expect(sequence(later), greaterThan(sequence(build())));
  });

  test('an alarm on the day itself rings that morning', () {
    expect(build(alarmDaysBefore: 0), contains('TRIGGER:PT9H'));
  });

  test('text is escaped', () {
    expect(
      build(summary: 'TV; 55", black\\white\nline 2'),
      contains(r'SUMMARY:TV\; 55"\, black\\white\nline 2'),
    );
  });

  test('long lines fold at 75 octets without splitting a character', () {
    final summary = 'テレビ' * 20;
    final lines = build(summary: summary).split('\r\n');
    for (final line in lines) {
      expect(utf8.encode(line).length, lessThanOrEqualTo(75));
    }
    final start = lines.indexWhere((l) => l.startsWith('SUMMARY:'));
    final unfolded = StringBuffer(lines[start]);
    for (final l in lines.skip(start + 1).takeWhile((l) => l.startsWith(' '))) {
      unfolded.write(l.substring(1));
    }
    expect(unfolded.toString(), 'SUMMARY:$summary');
  });
}
