import 'db/app_database.dart';

const appLockEnabledKey = 'app_lock_enabled';
const lastSchedulerErrorKey = 'last_scheduler_error';

class SettingsStore {
  SettingsStore(this._db);

  final AppDatabase _db;

  Future<String?> read(String key) async {
    final row = await (_db.select(
      _db.settings,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> write(String key, String value) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));
}
