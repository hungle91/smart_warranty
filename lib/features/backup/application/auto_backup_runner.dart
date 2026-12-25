import 'dart:io';

import '../../../core/crypto/backup_key.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/result.dart';
import '../domain/auto_backup.dart';
import '../domain/backup.dart';
import '../domain/backup_folder.dart';
import 'backup_digest.dart';

/// One automatic backup from start to end (design section 6.6): whether to
/// run at all, the backup into a temp file, its copy into the folder, the
/// sweep of older ones, and what is noted for the next run. The app and a
/// background job both use it, so it knows nothing of either.
class AutoBackupRunner {
  AutoBackupRunner({
    required this.store,
    required this.vault,
    required this.folder,
    required this.source,
    required this.write,
    required this.allowed,
    required this.busy,
    required this.lock,
    required this.clock,
  });

  final AutoBackupStore store;
  final BackupKeyVault vault;
  final BackupFolder folder;
  final BackupSource source;

  /// Starts a backup under the key into a temp file, as
  /// `BackupWriter.startWithKey` does.
  final Future<BackupJob> Function(BackupKey key, BackupOptions options) write;

  /// Whether the user may have automatic backups now.
  final Future<bool> Function() allowed;

  /// Whether a backup or a restore that the user started is under way.
  final Future<bool> Function() busy;
  final AutoBackupLock lock;
  final Clock clock;

  /// [asked] is the user asking for a backup now: the frequency does not hold
  /// that back, but data the last backup already holds still writes nothing.
  Future<AutoBackupOutcome> run({bool asked = false}) async {
    final (:config, :state) = await store.read();
    final now = clock();
    final skip = autoBackupSkip(config, state, now, asked: asked);
    if (skip != null) return AutoBackupSkipped(skip);
    if (!await allowed()) {
      return const AutoBackupSkipped(AutoBackupSkip.noPremium);
    }
    if (await busy() || !await lock.take()) {
      return const AutoBackupSkipped(AutoBackupSkip.busy);
    }
    try {
      return await _run(config, state, now);
    } finally {
      await lock.release();
    }
  }

  Future<AutoBackupOutcome> _run(
    AutoBackupConfig config,
    AutoBackupState state,
    DateTime now,
  ) async {
    Future<AutoBackupOutcome> fail(
      AutoBackupProblem problem,
      AppFailure failure,
    ) async {
      await store.writeState(
        state.failed(
          at: now,
          problem: problem,
          detail: '${failure.runtimeType}: ${failure.message ?? ''}',
        ),
      );
      return AutoBackupFailed(problem, failure);
    }

    final BackupKey key;
    switch (await vault.read()) {
      case Ok(value: final kept?):
        key = kept;
      case Ok():
        return fail(
          AutoBackupProblem.keyLost,
          const KeyMissingFailure('no backup key is kept'),
        );
      case Err(:final failure):
        return fail(keyProblemOf(failure), failure);
    }

    final options = BackupOptions(thumbnailsOnly: config.thumbnailsOnly);
    final read = await source.read(options);
    if (read case Err(:final failure)) {
      return fail(AutoBackupProblem.temporary, failure);
    }
    final digest = await backupDigest(
      (read as Ok<BackupData>).value,
      thumbnailsOnly: config.thumbnailsOnly,
      keyMark: key.mark,
    );
    if (digest == state.lastDigest) {
      // What could not be written earlier is no longer there to write.
      if (state.failingSince != null) await store.writeState(state.recovered());
      return const AutoBackupSkipped(AutoBackupSkip.unchanged);
    }

    final written = await _lastEvent(await write(key, options));
    if (written is! BackupReady) {
      return fail(
        AutoBackupProblem.temporary,
        written is BackupFailed
            ? written.failure
            : const UnknownFailure('the backup stopped'),
      );
    }
    final file = File(written.path);
    try {
      final token = config.folder!.token;
      final name = autoBackupFileName(config.installTag, now);
      final copied = await folder.copyIn(token, file, name);
      if (copied case Err(:final failure)) {
        return await fail(folderProblemOf(failure), failure);
      }
      final inFolder = (copied as Ok<BackupFolderFile>).value;
      if (!autoBackupIsWhole(inFolder, name: name, bytes: written.bytes)) {
        await folder.delete(token, inFolder.name);
        return await fail(
          AutoBackupProblem.temporary,
          UnknownFailure(
            'the folder holds ${inFolder.bytes} of ${written.bytes} bytes '
            'as ${inFolder.name}',
          ),
        );
      }
      // A folder picked while this ran holds nothing of it. Noting a backup
      // would leave that folder empty until the data changes again.
      if ((await store.read()).config.folder?.token != token) {
        return const AutoBackupSkipped(AutoBackupSkip.busy);
      }
      final versions = await _sweep(config, token, unknown: state.versions + 1);
      await store.writeState(
        state.succeeded(
          at: now,
          digest: digest,
          bytes: written.bytes,
          versions: versions,
        ),
      );
      if (countsAsBackup(config.folder!.place)) await store.markBackedUp(now);
      return AutoBackupWritten(
        name: name,
        bytes: written.bytes,
        versions: versions,
      );
    } finally {
      try {
        if (await file.exists()) await file.delete();
      } on FileSystemException {
        // The temp folder is emptied before the next run.
      }
    }
  }

  /// Removes what the folder no longer needs and says how many backups of
  /// this install are left. The new backup is in by now: nothing that fails
  /// here takes that back.
  Future<int> _sweep(
    AutoBackupConfig config,
    String token, {
    required int unknown,
  }) async {
    final listed = await folder.list(token);
    if (listed is! Ok<List<BackupFolderFile>>) return unknown;
    final sweep = autoBackupSweep(
      listed.value,
      installTag: config.installTag,
      keep: config.keep,
    );
    for (final name in sweep.leftovers) {
      await folder.delete(token, name);
    }
    var left = sweep.kept;
    for (final name in sweep.old) {
      if (await folder.delete(token, name) is! Ok) left++;
    }
    return left;
  }

  static Future<BackupEvent?> _lastEvent(BackupJob job) async {
    BackupEvent? last;
    await for (final event in job.events) {
      last = event;
    }
    return last;
  }
}
