import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/crypto/backup_key.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/entitlements/providers.dart';
import '../../../core/utils/result.dart';
import '../../entitlements/providers.dart';
import '../../reminders/providers.dart';
import '../domain/auto_backup.dart';
import '../domain/backup_folder.dart';
import '../providers.dart';

/// What the app knows of automatic backups, for every screen that says
/// something about them (design section 6.6).
class AutoBackupStatus {
  const AutoBackupStatus({
    required this.config,
    required this.state,
    required this.allowed,
    this.running = false,
  });

  final AutoBackupConfig config;
  final AutoBackupState state;

  /// Premium, or the days after it in which backups go on.
  final bool allowed;

  /// A backup the user asked for is being written.
  final bool running;

  AutoBackupHalt? haltAt(DateTime now) =>
      autoBackupHalt(config, state, now, allowed: allowed);
}

final autoBackupProvider =
    AsyncNotifierProvider.autoDispose<AutoBackupController, AutoBackupStatus>(
      AutoBackupController.new,
    );

class AutoBackupController extends AsyncNotifier<AutoBackupStatus> {
  var _running = false;

  @override
  Future<AutoBackupStatus> build() {
    // A purchase lifts the pause of an ended Premium at once.
    ref.watch(entitlementProvider);
    return _read();
  }

  AutoBackupStore get _store => ref.read(autoBackupStoreProvider);

  Future<AutoBackupStatus> _read() async {
    final (:config, :state) = await _store.read();
    final gate = await ref.read(featureGateProvider)(const AutoBackup());
    return AutoBackupStatus(
      config: config,
      state: state,
      allowed: gate is Allowed,
      running: _running,
    );
  }

  Future<void> _refresh() async => state = AsyncData(await _read());

  /// Runs [body] to its end even when the page that asked for it closes.
  Future<T> _hold<T>(Future<T> Function() body) async {
    final link = ref.keepAlive();
    try {
      return await body();
    } finally {
      link.close();
    }
  }

  /// A notice of failing backups is set, moved or taken away by the
  /// scheduler; its next run covers a miss.
  void _reschedule() =>
      unawaited(ref.read(rescheduleNotificationsProvider)().catchError((_) {}));

  Future<Result<BackupKey>> _keyOf(String password) async {
    try {
      return Ok(await ref.read(backupKeyMakerProvider)(password));
    } on Object catch (e) {
      return Err(CryptoFailure('no backup key made: $e'));
    }
  }

  /// Asks for the folder, then keeps a key made from [password] and turns
  /// automatic backups on. False when no folder was picked. The first backup
  /// starts at once, so a folder that cannot be written shows while the user
  /// is still here.
  Future<Result<bool>> turnOn(String password) => _hold(() async {
    final folders = ref.read(backupFolderProvider);
    final picked = await folders.pick();
    if (picked case Err(:final failure)) return Err(failure);
    final folder = (picked as Ok<BackupFolderInfo?>).value;
    if (folder == null) return const Ok(false);
    final key = await _keyOf(password);
    final kept = switch (key) {
      Ok(:final value) => await ref.read(backupKeyVaultProvider).write(value),
      Err(:final failure) => Err<void>(failure),
    };
    if (kept case Err(:final failure)) {
      await folders.release(folder.token);
      return Err(failure);
    }
    final config = (await _store.read()).config;
    await _store.writeState(const AutoBackupState());
    await _store.writeConfig(
      config.copyWith(
        enabled: true,
        folder: folder,
        installTag: config.installTag.isEmpty
            ? newInstallTag(Random.secure())
            : null,
        paused: false,
      ),
    );
    await _refresh();
    unawaited(backUpNow());
    return const Ok(true);
  });

  /// The backups already written stay in the folder. The key goes: turning
  /// backups on again asks for a password.
  Future<void> turnOff() => _hold(() async {
    final config = (await _store.read()).config;
    await _store.writeConfig(
      AutoBackupConfig(
        frequency: config.frequency,
        keep: config.keep,
        thumbnailsOnly: config.thumbnailsOnly,
        installTag: config.installTag,
      ),
    );
    await _store.writeState(const AutoBackupState());
    await _refresh();
    _reschedule();
    await ref.read(autoBackupTriggerProvider).cancel();
    if (config.folder case final folder?) {
      await ref.read(backupFolderProvider).release(folder.token);
    }
    await ref.read(backupKeyVaultProvider).delete();
  });

  /// False when no folder was picked. The backups in the folder used until
  /// now stay there, and the next one, started at once, is whole.
  Future<Result<bool>> changeFolder() => _hold(() async {
    final folders = ref.read(backupFolderProvider);
    final picked = await folders.pick();
    if (picked case Err(:final failure)) return Err(failure);
    final folder = (picked as Ok<BackupFolderInfo?>).value;
    if (folder == null) return const Ok(false);
    final config = (await _store.read()).config;
    final old = config.folder;
    await _store.writeState(const AutoBackupState());
    await _store.writeConfig(config.copyWith(folder: folder));
    if (old != null && old.token != folder.token) {
      await folders.release(old.token);
    }
    await _refresh();
    _reschedule();
    unawaited(backUpNow());
    return const Ok(true);
  });

  Future<void> setFrequency(AutoBackupFrequency frequency) =>
      _change((c) => c.copyWith(frequency: frequency));

  Future<void> setKeep(int keep) => _change((c) => c.copyWith(keep: keep));

  Future<void> setThumbnailsOnly(bool value) =>
      _change((c) => c.copyWith(thumbnailsOnly: value));

  /// Lets backups go on after a key reset held them back.
  Future<void> resume() => _change((c) => c.copyWith(paused: false));

  Future<void> _change(
    AutoBackupConfig Function(AutoBackupConfig config) change,
  ) => _hold(() async {
    await _store.writeConfig(change((await _store.read()).config));
    await _refresh();
  });

  /// Whether [password] opens the backups being written now. Null when the
  /// kept key cannot be read, so there is nothing to compare with.
  Future<bool?> checkPassword(String password) => _hold(() async {
    final kept = await ref.read(backupKeyVaultProvider).read();
    if (kept case Ok(value: final key?)) {
      return ref.read(backupKeyCheckProvider)(key, password);
    }
    return null;
  });

  /// A new key for the backups from now on. Those already in the folder keep
  /// the password they were written with.
  Future<Result<void>> changePassword(String password) => _hold(() async {
    final key = await _keyOf(password);
    final kept = switch (key) {
      Ok(:final value) => await ref.read(backupKeyVaultProvider).write(value),
      Err(:final failure) => Err<void>(failure),
    };
    if (kept is Err) return kept;
    // A lost key is what this puts right.
    final state = (await _store.read()).state;
    if (state.problem == AutoBackupProblem.keyLost) {
      await _store.writeState(state.recovered());
    }
    await _refresh();
    _reschedule();
    return kept;
  });

  /// A backup now, whatever the frequency says. Data the last backup already
  /// holds still writes nothing.
  Future<AutoBackupOutcome> backUpNow() => _hold(() async {
    if (_running) return const AutoBackupSkipped(AutoBackupSkip.busy);
    _running = true;
    await _refresh();
    try {
      return await ref.read(autoBackupRunProvider)(asked: true);
    } on Object catch (e) {
      return AutoBackupFailed(
        AutoBackupProblem.temporary,
        UnknownFailure('$e'),
      );
    } finally {
      _running = false;
      ref.invalidate(lastBackupAtProvider);
      _reschedule();
      await _refresh();
    }
  });
}
