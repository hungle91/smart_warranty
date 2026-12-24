import '../../../core/db/app_database.dart';
import '../../../core/utils/currencies.dart' show maxPriceMinor;
import '../../../core/utils/ids.dart';
import '../../items/data/item_rows.dart';
import '../../items/domain/dates.dart';
import '../../items/domain/item_validation.dart';
import '../../reminders/data/reminder_rows.dart';
import '../data/backup_migrator.dart';

/// The backup's rows without those that would break the app once stored,
/// and how many were left out. Of rows sharing a key the first sound one
/// stays: a second insert would break the primary key and fail the restore.
/// Runs on the reader's worker isolate.
({BackupTables tables, int damaged}) dropDamagedRows(BackupTables tables) {
  var damaged = 0;
  final out = <String, List<Map<String, dynamic>>>{};
  for (final MapEntry(key: name, value: rows) in tables.entries) {
    final ok = _checks[name];
    final keyField = _keyFields[name];
    if (ok == null && keyField == null) {
      out[name] = rows;
      continue;
    }
    final seen = <Object?>{};
    out[name] = [
      for (final row in rows)
        if ((ok == null || _passes(ok, row)) &&
            (keyField == null || seen.add(row[keyField])))
          row,
    ];
    damaged += rows.length - out[name]!.length;
  }
  return (tables: out, damaged: damaged);
}

const _keyFields = {
  'items': 'id',
  'reminders': 'id',
  'attachments': 'id',
  'coverages': 'id',
  'service_events': 'id',
  'settings': 'key',
};

final _checks = <String, bool Function(Map<String, dynamic>)>{
  'items': _itemOk,
  'reminders': _reminderOk,
  'attachments': _attachmentOk,
  'coverages': _coverageOk,
  'service_events': _eventOk,
  'household_members': _memberOk,
};

bool _passes(bool Function(Map<String, dynamic>) ok, Map<String, dynamic> row) {
  try {
    return ok(row);
  } on Object {
    return false;
  }
}

bool _itemOk(Map<String, dynamic> j) {
  if (![j['purchaseDate'], j['warrantyEnd']].every(_dayInRange) ||
      ![j['createdAt'], j['updatedAt'], j['deletedAt']].every(_timeInRange)) {
    return false;
  }
  final row = ItemRow.fromJson(j);
  if (!isUuid(row.id) || !_fitsNameCheck(row.name, 160)) return false;
  final item = itemFromRow(
    row,
    serial: j['serial'] as String?,
    invoiceNo: j['invoiceNo'] as String?,
    notes: j['notes'] as String?,
  );
  // cast<int>() is lazy: copying the list checks every element.
  List<int>.of(item.reminderOffsetsOverride ?? const []);
  // Today is the last day allowed, so a purchase after the restoring phone's
  // today passes: clocks and time zones differ between phones.
  return validateItem(item, _lastDay).isEmpty;
}

bool _reminderOk(Map<String, dynamic> j) {
  if (![
        j['dueDate'],
        j['snoozedUntil'],
        j['lastNotifiedOn'],
      ].every(_dayInRange) ||
      ![j['createdAt'], j['updatedAt']].every(_timeInRange)) {
    return false;
  }
  final row = ReminderRow.fromJson(j);
  // An unknown type or status would sit in the table, never shown.
  return reminderFromRow(row) != null &&
      row.timeOfDay >= 0 &&
      row.timeOfDay < 1440 &&
      row.repeatDays >= 0 &&
      row.repeatDays <= 36500 &&
      // Android notification ids are 32-bit.
      row.notificationId >= -0x80000000 &&
      row.notificationId <= 0x7fffffff;
}

bool _attachmentOk(Map<String, dynamic> j) {
  if (![j['createdAt'], j['deletedAt']].every(_timeInRange)) return false;
  // Restore takes these from the stored file; a backup leaves paths out.
  AttachmentRow.fromJson({
    ...j,
    'blobPath': '',
    'thumbPath': null,
    'sizeBytes': 0,
    'sha256': '',
    'mimeType': '',
  });
  return true;
}

/// An unknown kind stays: a later version of the same schema may have
/// written it, and the row shows again once the app knows the kind.
bool _coverageOk(Map<String, dynamic> j) {
  if (![j['startDate'], j['endDate']].every(_dayInRange) ||
      ![j['createdAt'], j['updatedAt'], j['deletedAt']].every(_timeInRange)) {
    return false;
  }
  final row = CoverageRow.fromJson(j);
  return isUuid(row.id) &&
      row.kind.isNotEmpty &&
      row.endDate >= row.startDate &&
      (row.costMinor ?? 0) >= 0;
}

/// An unknown type or status stays, for the same reason as a coverage kind.
bool _eventOk(Map<String, dynamic> j) {
  if (![j['eventDate'], j['repairWarrantyEnd']].every(_dayInRange) ||
      ![j['createdAt'], j['updatedAt'], j['deletedAt']].every(_timeInRange)) {
    return false;
  }
  final row = ServiceEventRow.fromJson(j);
  final cost = row.costMinor ?? 0;
  return isUuid(row.id) &&
      row.type.isNotEmpty &&
      cost >= 0 &&
      cost <= maxPriceMinor &&
      [
        j['description'],
        j['reference'],
        j['provider'],
      ].every((v) => v == null || v is String);
}

bool _memberOk(Map<String, dynamic> j) =>
    _fitsNameCheck(MemberRow.fromJson({'rev': 0, ...j}).name, 40);

/// Fits the table's CHECK, which measures the name untrimmed and, like
/// SQLite's length(), only up to the first NUL. A failed insert would roll
/// back the whole restore.
bool _fitsNameCheck(String name, int max) =>
    name.isNotEmpty && name.length <= max && !name.contains('\u0000');

// Every date CSV import takes (four-digit years), so a restore never drops
// what the app itself stored; far enough inside DateTime that a warranty
// of 600 months still fits.
final _firstDay = DateTime.utc(0);
final _lastDay = DateTime.utc(9999, 12, 31);

bool _dayInRange(Object? v) =>
    v == null ||
    v is int && v >= toEpochDay(_firstDay) && v <= toEpochDay(_lastDay);

bool _timeInRange(Object? v) =>
    v == null ||
    v is int &&
        v >= _firstDay.millisecondsSinceEpoch &&
        v < _lastDay.add(const Duration(days: 1)).millisecondsSinceEpoch;
