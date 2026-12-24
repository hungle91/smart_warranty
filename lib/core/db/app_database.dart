import 'package:drift/drift.dart';
import 'package:sqlite3/sqlite3.dart' show SqlError;

import '../utils/text_fold.dart';
import 'busy_wait.dart';
import 'db_open_problem.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Items,
    Categories,
    Rooms,
    HouseholdMembers,
    Settings,
    Attachments,
    Coverages,
    ServiceEvents,
    Reminders,
    EntitlementCache,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  static const latestSchemaVersion = 10;

  @override
  int get schemaVersion => latestSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      // Drift reads the version before this runs and commits each statement
      // on its own. The UI and a background isolate can both get here,
      // and a kill mid-way would leave a half-migrated file, so the steps run
      // in one write transaction against a version read inside it.
      // Rebuilding a table must not cascade into the rows that point at it,
      // and the pragma is ignored once a transaction is open.
      await customStatement('PRAGMA foreign_keys = OFF');
      await _beginImmediate();
      try {
        final current = await _intPragma('user_version');
        if (current < to) {
          await _upgrade(m, current);
          await customStatement('PRAGMA user_version = $to');
        }
        await customStatement('COMMIT');
      } catch (_) {
        await customStatement('ROLLBACK').catchError((_) {});
        rethrow;
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Waits for the write lock up to [migrationLockWait], longer than
  /// `installBusyWait` does.
  Future<void> _beginImmediate() async {
    final waited = Stopwatch()..start();
    while (true) {
      try {
        await customStatement('BEGIN IMMEDIATE');
        return;
      } on Object catch (e) {
        if (!_isBusy(e) || waited.elapsed > migrationLockWait) rethrow;
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    }
  }

  static bool _isBusy(Object e) =>
      sqliteCauseOf(e)?.resultCode == SqlError.SQLITE_BUSY;

  Future<int> _intPragma(String name) async =>
      (await customSelect('PRAGMA $name').getSingle()).data.values.single
          as int;

  Future<void> _upgrade(Migrator m, int from) async {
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
    if (from < 6) {
      await m.createTable(householdMembers);
      await m.createIndex(idxHouseholdMembersName);
      await _addMemberReference();
    }
    // Below v5 the table was just created with this column already in it.
    if (from >= 5 && from < 7) {
      await m.addColumn(entitlementCache, entitlementCache.requestDate);
    }
    if (from < 8) {
      await m.createTable(coverages);
      await m.createIndex(idxCoveragesItemId);
      await m.addColumn(items, items.coverageEnd);
      await m.createIndex(idxItemsCoverageEnd);
      await customStatement('UPDATE items SET coverage_end = warranty_end');
      await m.addColumn(categories, categories.deletedAt);
      await m.addColumn(categories, categories.rev);
      await m.addColumn(rooms, rooms.deletedAt);
      await m.addColumn(rooms, rooms.rev);
    }
    // Below v6 the table was just created with these columns already in it.
    if (from >= 6 && from < 8) {
      await m.addColumn(householdMembers, householdMembers.deletedAt);
      await m.addColumn(householdMembers, householdMembers.rev);
    }
    if (from < 9) {
      await m.createTable(serviceEvents);
      await m.createIndex(idxServiceEventsItemId);
    }
    // Below v9 the table was just created with these columns already in it.
    if (from >= 9 && from < 10) {
      await m.addColumn(serviceEvents, serviceEvents.providerEnc);
      await m.addColumn(serviceEvents, serviceEvents.costMinor);
      await m.addColumn(serviceEvents, serviceEvents.currency);
      await m.addColumn(serviceEvents, serviceEvents.repairWarrantyEnd);
    }
  }

  /// SQLite cannot add a foreign key to a column, so `items` is copied into a
  /// new table. `Migrator.alterTable` opens its own transaction, which cannot
  /// nest in the one around the whole upgrade. The new table is built from the
  /// stored SQL, not from [items], so columns added after v6 stay out of it.
  Future<void> _addMemberReference() async {
    final schema = await customSelect(
      "SELECT type, sql FROM sqlite_master "
      "WHERE tbl_name = 'items' AND sql IS NOT NULL",
    ).get();
    String sqlOf(QueryRow row) => row.read<String>('sql');
    final table = sqlOf(
      schema.singleWhere((r) => r.read<String>('type') == 'table'),
    );
    final column = RegExp(r'("?responsible_member_id"? TEXT) NULL');
    if (!column.hasMatch(table)) {
      throw StateError('items.responsible_member_id is not as expected');
    }
    await customStatement(
      table
          .replaceFirst(RegExp(r'"?\bitems\b"?'), 'items_new')
          .replaceFirstMapped(
            column,
            (m) =>
                '${m[1]} REFERENCES household_members(id) ON DELETE SET NULL',
          ),
    );
    await customStatement('INSERT INTO items_new SELECT * FROM items');
    await customStatement('DROP TABLE items');
    await customStatement('ALTER TABLE items_new RENAME TO items');
    for (final index in schema.where(
      (r) => r.read<String>('type') == 'index',
    )) {
      await customStatement(sqlOf(index));
    }
  }

  /// Items are searched and sorted by keys derived from their text. The item
  /// repository keeps them up to date; anything that writes items some other
  /// way (an import, a restore, a sync) has to call this afterwards. It also
  /// runs at startup as a safety net. Returns how many rows it had to fix.
  ///
  /// Call it inside a transaction, so the row updates commit once. It cannot
  /// open one itself: the migration runs it inside its own `BEGIN`.
  ///
  /// The v3 migration calls it too, so it reads only columns that exist from
  /// v3 on: a full `select(items)` would ask for columns added later.
  Future<int> reindexSearchKeys() async {
    final t = items;
    final query = selectOnly(t)
      ..addColumns([
        t.id,
        t.name,
        t.brand,
        t.model,
        t.retailer,
        t.searchKey,
        t.nameKey,
      ]);
    var fixed = 0;
    for (final row in await query.get()) {
      final name = row.read(t.name)!;
      final searchKey = buildSearchKey(
        name,
        row.read(t.brand),
        row.read(t.model),
        row.read(t.retailer),
      );
      final nameKey = foldForSearch(name);
      if (row.read(t.searchKey) == searchKey &&
          row.read(t.nameKey) == nameKey) {
        continue;
      }
      final id = row.read(t.id)!;
      await (update(t)..where((r) => r.id.equals(id))).write(
        ItemsCompanion(searchKey: Value(searchKey), nameKey: Value(nameKey)),
      );
      fixed++;
    }
    return fixed;
  }

  /// Sets `items.coverage_end` of [itemId], or of every item. Anything that
  /// writes an item's warranty end or its coverages calls this in the same
  /// transaction.
  Future<void> refreshCoverageEnd([String? itemId]) => customUpdate(
    'UPDATE items SET coverage_end = COALESCE('
    '(SELECT MAX(MAX(c.end_date), COALESCE(items.warranty_end, '
    'MAX(c.end_date))) FROM coverages c WHERE c.item_id = items.id '
    "AND c.kind = 'EXTENDED_WARRANTY' AND c.deleted_at IS NULL), "
    'warranty_end)'
    '${itemId == null ? '' : ' WHERE id = ?'}',
    variables: [if (itemId != null) Variable(itemId)],
    updates: {items},
  );

  Future<Map<String, String>> readSettings() async {
    final rows = await select(settings).get();
    return {for (final r in rows) r.key: r.value};
  }
}
