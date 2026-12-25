import '../../../core/settings_store.dart';
import '../domain/auto_backup.dart';
import '../domain/backup.dart';

class SettingsAutoBackupStore implements AutoBackupStore {
  SettingsAutoBackupStore(this._settings);

  final SettingsStore _settings;

  @override
  Future<({AutoBackupConfig config, AutoBackupState state})> read() async {
    final settings = await _settings.readAll();
    return (
      config: AutoBackupConfig.fromMap(settings),
      state: AutoBackupState.fromMap(settings),
    );
  }

  // Each in one write: half a state would describe a run that never was.
  @override
  Future<void> writeConfig(AutoBackupConfig config) =>
      _settings.writeAll(config.toMap());

  @override
  Future<void> writeState(AutoBackupState state) =>
      _settings.writeAll(state.toMap());

  @override
  Future<void> markBackedUp(DateTime at) =>
      _settings.write(backupLastAtKey, at.toUtc().toIso8601String());
}
