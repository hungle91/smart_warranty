import 'dart:io';
import 'dart:math';

import 'package:path/path.dart' as p;

import '../../../core/utils/clock.dart';
import '../../attachments/application/attachment_share_controller.dart';
import '../../items/domain/item.dart';
import '../domain/calendar_gateway.dart';
import '../domain/ics.dart';

/// Puts the last day of an item's cover in the user's calendar: as a new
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

  /// [title] names the item; [defaultOffsets] are the reminder days of the
  /// settings, used when the item has none of its own.
  Future<void> call(
    Item item, {
    required String title,
    required List<int> defaultOffsets,
  }) async {
    final day = item.coverageEnd;
    if (day == null) return;
    if (await _gateway.insertAllDayEvent(title: title, day: day)) return;
    final offsets = item.reminderOffsetsOverride ?? defaultOffsets;
    final dir = _exportsDir();
    await dir.create(recursive: true);
    final file = File(p.join(dir.path, 'warranty-${item.id}.ics'));
    await file.writeAsString(
      warrantyEndIcs(
        itemId: item.id,
        summary: title,
        day: day,
        alarmDaysBefore: offsets.fold(0, max),
        stamp: _clock(),
      ),
      flush: true,
    );
    await _share(file, name: 'warranty.ics', mimeType: 'text/calendar');
  }
}
