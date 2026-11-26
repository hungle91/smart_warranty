import 'package:drift/drift.dart';
import 'package:drift/isolate.dart' show DriftRemoteException;
import 'package:sqlite3/sqlite3.dart' show SqliteException;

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
      // Drift reads the version before this runs and commits each statement
      // on its own. The UI and a background isolate can both get here,
      // and a kill mid-way would leave a half-migrated file, so the steps run
      // in one write transaction against a version read inside it.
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

  static const migrationLockWait = Duration(seconds: 30);

  /// Waits for the write lock on the clock. SQLite's own busy wait counts
  /// one-second sleeps without measuring them, and on Linux and Android
  /// builds those sleeps can end early, turning 30 s into a third of one.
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

  static bool _isBusy(Object e) {
    final cause = e is DriftRemoteException ? e.remoteCause : e;
    return cause is SqliteException && cause.resultCode == 5;
  }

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

  Future<Map<String, String>> readSettings() async {
    final rows = await select(settings).get();
    return {for (final r in rows) r.key: r.value};
  }
}
