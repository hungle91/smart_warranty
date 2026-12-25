import 'dart:io';
import 'dart:math';

import 'package:path/path.dart' as p;

import '../../../core/utils/clock.dart';
import '../../attachments/application/attachment_share_controller.dart';
import '../../items/domain/item.dart';
import '../domain/calendar_gateway.dart';
import '../domain/ics.dart';

/// Puts a day in the user's calendar: as a new
/// event in their calendar app, or where none takes it as an `.ics` file to
/// share. Android calendar apps do not open a shared `.ics`, so the file is
/// only the fallback.
class AddToCalendar {
  AddToCalendar(this._gateway, this._share, this._exportsDir, this._clock);

  final CalendarGateway _gateway;
  final FileSharer _share;

  /// Asked for only when a file is written.
  final Directory Function() _exportsDir;
  final Clock _clock;

  /// The last day of [item]'s cover. [title] names the item;
  /// [defaultOffsets] are the reminder days of the settings, used when the
  /// item has none of its own.
  Future<void> call(
    Item item, {
    required String title,
    required List<int> defaultOffsets,
  }) async {
    final day = item.coverageEnd;
    if (day == null) return;
    await event(
      uid: item.id,
      title: title,
      day: day,
      alarmDaysBefore: (item.reminderOffsetsOverride ?? defaultOffsets).fold(
        0,
        max,
      ),
    );
  }

  /// [uid] is the same each time the same thing is added.
  Future<void> event({
    required String uid,
    required String title,
    required DateTime day,
    int alarmDaysBefore = 0,
  }) async {
    if (await _gateway.insertAllDayEvent(title: title, day: day)) return;
    final dir = _exportsDir();
    await dir.create(recursive: true);
    final file = File(p.join(dir.path, 'calendar-event.ics'));
    await file.writeAsString(
      allDayEventIcs(
        uid: uid,
        summary: title,
        day: day,
        alarmDaysBefore: alarmDaysBefore,
        stamp: _clock(),
      ),
      flush: true,
    );
    await _share(file, name: 'event.ics', mimeType: 'text/calendar');
  }
}
