import 'db/app_database.dart';

class SettingsStore {
  SettingsStore(this._db);

  final AppDatabase _db;

  Future<void> write(String key, String value) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));
}
