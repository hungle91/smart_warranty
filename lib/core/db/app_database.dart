import 'package:drift/drift.dart';

import '../utils/text_fold.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Items, Categories, Rooms, Settings, Attachments])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 3;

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
        await _backfillSearchKeys();
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> _backfillSearchKeys() async {
    for (final row in await select(items).get()) {
      await (update(items)..where((t) => t.id.equals(row.id))).write(
        ItemsCompanion(
          searchKey: Value(
            buildSearchKey(row.name, row.brand, row.model, row.retailer),
          ),
          nameKey: Value(foldForSearch(row.name)),
        ),
      );
    }
  }

  Future<Map<String, String>> readSettings() async {
    final rows = await select(settings).get();
    return {for (final r in rows) r.key: r.value};
  }
}
