import '../../../core/utils/result.dart';
import 'maintenance_record.dart';

abstract interface class MaintenanceRepository {
  /// Live maintenance records of an item, newest first.
  Stream<List<MaintenanceRecord>> watchByItem(String itemId);

  /// Updates the day, cost, place and note of a stored record. Only finishing
  /// a reminder creates one.
  Future<Result<void>> save(MaintenanceRecord record);

  Future<Result<void>> softDelete(String id);
}
