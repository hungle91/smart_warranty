import '../../../core/utils/result.dart';
import 'repair.dart';

abstract interface class RepairRepository {
  /// Live repairs of an item, newest first.
  Stream<List<Repair>> watchByItem(String itemId);

  /// Null when the repair is gone or deleted.
  Future<Repair?> find(String id);

  /// Inserts or updates. Text is stored trimmed; an empty provider is none.
  Future<Result<Repair>> save(Repair repair);

  Future<Result<void>> softDelete(String id);
}
