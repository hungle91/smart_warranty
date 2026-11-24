import 'package:drift/drift.dart';

import '../utils/text_fold.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Items,
    Categories,
    Rooms,
    Settings,
    Attachments,
    Reminders,
    EntitlementCache,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  static const latestSchemaVersion = 5;

  @override
  int get schemaVersion => latestSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(attachments);
        await m.createIndex(idxAttachmentsItemId);
        await m.createIndex(idxAttachmentsDeletedAt);
      }
      if (from < 3) {
        await m.addColumn(items, items.searchKey);
        await m.addColumn(items, items.nameKey);
        await reindexSearchKeys();
      }
      if (from < 4) {
        await m.createTable(reminders);
        await m.createIndex(idxRemindersItemId);
      }
      if (from < 5) {
        await m.createTable(entitlementCache);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Items are searched and sorted by keys derived from their text. The item
  /// repository keeps them up to date; anything that writes items some other
  /// way (an import, a restore, a sync) has to call this afterwards. It also
  /// runs at startup as a safety net. Returns how many rows it had to fix.
  Future<int> reindexSearchKeys() async {
    var fixed = 0;
    for (final row in await select(items).get()) {
      final searchKey = buildSearchKey(
        row.name,
        row.brand,
        row.model,
        row.retailer,
      );
      final nameKey = foldForSearch(row.name);
      if (row.searchKey == searchKey && row.nameKey == nameKey) continue;
      await (update(items)..where((t) => t.id.equals(row.id))).write(
        ItemsCompanion(searchKey: Value(searchKey), nameKey: Value(nameKey)),
      );
      fixed++;
    }
    return fixed;
  }

  Future<Map<String, String>> readSettings() async {
    final rows = await select(settings).get();
    return {for (final r in rows) r.key: r.value};
  }
}
