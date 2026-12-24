import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/utils/currencies.dart' show maxPriceMinor;
import '../../items/domain/money.dart';

part 'maintenance_record.freezed.dart';

/// `service_events.type` of a maintenance record. Stored; never renamed.
const maintenanceEventType = 'MAINTENANCE';

const maintenanceNoteMax = 2000;
const maintenanceProviderMax = 120;

enum MaintenanceRecordError {
  noteTooLong,
  providerTooLong,
  dateInFuture,
  costOutOfRange,
}

/// One time the maintenance of an item was done. Finishing a `MAINTENANCE`
/// reminder writes it, with the reminder's UUID as [id].
@freezed
abstract class MaintenanceRecord with _$MaintenanceRecord {
  const factory MaintenanceRecord({
    required String id,
    required String itemId,

    /// The title of the finished reminder; empty when that is gone.
    required String title,
    required DateTime date,
    String? note,
    String? provider,
    Money? cost,
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default(0) int rev,
  }) = _MaintenanceRecord;
}

/// [today] is a UTC date, like every day in the domain.
List<MaintenanceRecordError> validateMaintenanceRecord(
  MaintenanceRecord record, {
  required DateTime today,
}) {
  final cost = record.cost;
  return [
    if ((record.note?.trim().length ?? 0) > maintenanceNoteMax)
      MaintenanceRecordError.noteTooLong,
    if ((record.provider?.trim().length ?? 0) > maintenanceProviderMax)
      MaintenanceRecordError.providerTooLong,
    if (record.date.isAfter(today)) MaintenanceRecordError.dateInFuture,
    if (cost != null && (cost.minor < 0 || cost.minor > maxPriceMinor))
      MaintenanceRecordError.costOutOfRange,
  ];
}
