import '../../../core/utils/result.dart';
import 'deleted_retention.dart';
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

  /// All-or-nothing in one transaction. The caller runs
  /// `ReminderSync.notifyChanged` once its own transaction has committed.
  Future<Result<void>> createMany(List<Item> items);

  /// Ids of every item row, deleted ones included.
  Future<Set<String>> allIds();
  Future<Result<Item>> get(String id);
  Stream<List<Item>> watchAll();

  Future<int> countLive();

  /// The newest live item whose barcode equals [code] after trimming.
  Future<Result<Item?>> findByBarcode(String code, {String? excludingId});

  /// Items deleted within [deletedItemRetention], most recently deleted first.
  Stream<List<Item>> watchDeleted();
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
