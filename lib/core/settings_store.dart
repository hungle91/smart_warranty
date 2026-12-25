import 'db/app_database.dart';

const appLockEnabledKey = 'app_lock_enabled';
const lastSchedulerErrorKey = 'last_scheduler_error';
const lastAppErrorKey = 'last_app_error';

/// Epoch ms of the last reset after a lost DEK. Items not edited since then
/// lost their encrypted fields and files, which a restore may fill back.
const keyResetAtKey = 'key_reset_at';

/// Present while Home should suggest a restore after a key reset.
const keyResetNoticeKey = 'key_reset_notice';

/// Launches in a row on which the keystore failed to give the DEK.
const keystoreFailedLaunchesKey = 'keystore_failed_launches';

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

  Future<Map<String, String>> readAll() => _db.readSettings();

  /// All or nothing: values that belong together are never half written.
  Future<void> writeAll(Map<String, String> values) =>
      _db.transaction(() async {
        for (final e in values.entries) {
          await write(e.key, e.value);
        }
      });
}
