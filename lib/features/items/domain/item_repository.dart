import '../../../core/utils/result.dart';
import 'item.dart';

const staleRevisionMessage = 'stale item revision';

abstract interface class ItemRepository {
  Future<Result<Item>> create(Item item);
  Future<Result<Item>> update(Item item);
  Future<Result<Item>> get(String id);
  Stream<List<Item>> watchAll();
  Future<Result<void>> softDelete(String id);
  Future<Result<void>> restore(String id);
  Future<int> purgeDeletedBefore(DateTime cutoff);
}
