import '../../../core/utils/result.dart';
import 'deleted_retention.dart';
import 'item.dart';
import 'item_health.dart';
import 'item_query.dart';

const staleRevisionMessage = 'stale item revision';

class PurgedItems {
  const PurgedItems(this.count, this.attachmentPaths);

  final int count;

  /// Encrypted files of the purged items, to be removed after the DB commit.
  final List<String> attachmentPaths;
}

/// A past term found by brand or, failing that, by category.
typedef WarrantyHistory = ({int months, bool byBrand});

abstract interface class ItemRepository {
  Future<Result<Item>> create(Item item);
  Future<Result<Item>> update(Item item);

  /// All-or-nothing in one transaction. The caller runs
  /// `ReminderSync.notifyChanged` once its own transaction has committed.
  Future<Result<void>> createMany(List<Item> items);

  /// Ids of every item row, deleted ones included.
  Future<Set<String>> allIds();
  Future<Result<Item>> get(String id);

  /// One live item with its encrypted fields, null once it is deleted. A field
  /// that cannot be decrypted is left out instead of failing the stream.
  Stream<Item?> watchOne(String id);

  /// The list streams ([watchAll], [watchList], [watchDeleted]) never decrypt:
  /// their items come without serial, invoice number and notes, and cannot be
  /// passed to [update].
  Stream<List<Item>> watchAll();

  /// The live items with their encrypted fields, read once: every one, newest
  /// first, or those [query] selects in its order. A field that cannot be
  /// decrypted is left out.
  Future<List<Item>> loadFull([ItemQuery? query]);

  Future<int> countLive();

  /// The newest live item whose barcode equals [code] after trimming.
  Future<Result<Item?>> findByBarcode(String code, {String? excludingId});

  /// The months of the newest live item with a month term and the same [brand]
  /// (ignoring case and accents), else the same [categoryId]. Items with an end date
  /// are skipped. Null when nothing matches.
  Future<WarrantyHistory?> lastWarrantyMonths({
    String? brand,
    String? categoryId,
  });

  /// Items deleted within [deletedItemRetention], most recently deleted first.
  Stream<List<Item>> watchDeleted();
  Stream<List<Item>> watchList(ItemQuery query);
  Stream<ItemSummary> watchSummary({
    required DateTime today,
    required int expiringSoonDays,
    required String primaryCurrency,
  });
  Stream<ItemHealth> watchHealth();
  Future<Result<void>> softDelete(String id);
  Future<Result<void>> restore(String id);

  /// Switches reminders for one item without rewriting its encrypted fields.
  Future<Result<void>> setRemindersEnabled(String id, bool enabled);
  Future<PurgedItems> purgeDeletedBefore(DateTime cutoff);
}
