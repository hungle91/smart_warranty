import '../../../core/utils/result.dart';
import 'item.dart';
import 'item_query.dart';

const staleRevisionMessage = 'stale item revision';

class PurgedItems {
  const PurgedItems(this.count, this.attachmentPaths);

  final int count;

  /// Encrypted files of the purged items, to be removed after the DB commit.
  final List<String> attachmentPaths;
}

abstract interface class ItemRepository {
  Future<Result<Item>> create(Item item);
  Future<Result<Item>> update(Item item);
  Future<Result<Item>> get(String id);
  Stream<List<Item>> watchAll();
  Stream<List<Item>> watchList(ItemQuery query);
  Stream<ItemSummary> watchSummary({
    required DateTime today,
    required int expiringSoonDays,
    required String primaryCurrency,
  });
  Future<Result<void>> softDelete(String id);
  Future<Result<void>> restore(String id);

  /// Switches reminders for one item without rewriting its encrypted fields.
  Future<Result<void>> setRemindersEnabled(String id, bool enabled);
  Future<PurgedItems> purgeDeletedBefore(DateTime cutoff);
}
