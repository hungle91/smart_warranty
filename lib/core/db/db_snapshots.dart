import 'dart:io';

import 'package:logging/logging.dart';
import 'package:sqlite3/sqlite3.dart';

import 'busy_wait.dart';

final _log = Logger('DbSnapshots');

/// Design section 4.4. N in `db.sqlite.pre-v<N>` is the version being left.
class DbSnapshots {
  DbSnapshots(this.dbFile, {required this.schemaVersion});

  static const keepForLaunches = 3;

  final File dbFile;
  final int schemaVersion;

  /// Must run before Drift opens the file. Never throws: a failed snapshot
  /// must not stop the migration. When a migration is pending it waits for the
  /// write lock, blocking this isolate, so the caller must not hold a
  /// transaction on the file.
  Future<void> takeBeforeMigration() async {
    try {
      if (!await dbFile.exists()) return;
      final db = sqlite3.open(dbFile.path);
      try {
        installBusyWait(db);
        if (!_pending(_userVersion(db))) return;
        // The UI isolate and a background isolate can both get here, and the
        // one that is not copying may be migrating. Holding the write lock
        // keeps the copy whole and the version read from it current.
        installBusyWait(db, timeout: migrationLockWait);
        db.execute('BEGIN IMMEDIATE');
        try {
          final version = _userVersion(db);
          if (!_pending(version)) return;
          final target = File(_snapshotPath(version));
          if (await target.exists()) return;
          final temp = File(
            '${target.path}.${DateTime.now().microsecondsSinceEpoch}.tmp',
          );
          try {
            await dbFile.copy(temp.path);
            // restorable() reports this as the date the snapshot was taken,
            // so it must not depend on whether copy keeps the source's time.
            await temp.setLastModified(DateTime.now());
            await temp.rename(target.path);
          } on Object {
            if (await temp.exists()) await temp.delete();
            rethrow;
          }
        } finally {
          db.execute('ROLLBACK');
        }
      } finally {
        db.close();
      }
    } on Object catch (e, st) {
      _log.warning('db snapshot failed', e, st);
    }
  }

  /// The count lives in a sidecar file because a failed migration leaves the
  /// app on an in-memory database. Files kept aside by a restore count too.
  Future<void> recordSuccessfulStart() async {
    try {
      final pattern = RegExp(
        '^${RegExp.escape(_name)}\\.(pre-v\\d+|failed-\\d+)\$',
      );
      await for (final entity in dbFile.parent.list()) {
        if (entity is! File || !pattern.hasMatch(_baseName(entity))) continue;
        final counter = File('${entity.path}.launches');
        final count = await _readCount(counter) + 1;
        if (count >= keepForLaunches) {
          await entity.delete();
          for (final suffix in ['.launches', '.tried', '-journal']) {
            final sidecar = File('${entity.path}$suffix');
            if (await sidecar.exists()) await sidecar.delete();
          }
        } else {
          await counter.writeAsString('$count');
        }
      }
    } on Object catch (e, st) {
      _log.warning('db snapshot cleanup failed', e, st);
    }
  }

  /// The newest snapshot a damaged database can be replaced with. One that a
  /// restore already used is not offered again.
  Future<({File file, int version, DateTime takenAt})?> restorable() async {
    try {
      ({File file, int version, DateTime takenAt})? best;
      await for (final entity in dbFile.parent.list()) {
        final match = _snapshotName.firstMatch(_baseName(entity));
        if (entity is! File || match == null) continue;
        if (await File('${entity.path}.tried').exists()) continue;
        final version = int.parse(match.group(1)!);
        if (best != null && best.version >= version) continue;
        best = (
          file: entity,
          version: version,
          takenAt: await entity.lastModified(),
        );
      }
      return best;
    } on Object catch (e, st) {
      _log.warning('listing snapshots failed', e, st);
      return null;
    }
  }

  /// The swap happens in [applyPendingRestore] on the next start, before
  /// anything in the app opens the file.
  Future<void> requestRestore(File snapshot) =>
      _marker.writeAsString(_baseName(snapshot));

  /// Asks the next start to move db.sqlite aside without a copy in its place,
  /// so the app opens an empty file that a backup can be restored into.
  Future<void> requestFreshStart() => _marker.writeAsString(_fresh);

  /// Whether a file replaced by a restore is still kept aside. Files on disk
  /// that only it knows of must not be swept as orphans meanwhile.
  Future<bool> holdsFailedFile() async {
    try {
      final pattern = RegExp('^${RegExp.escape(_name)}\\.failed-\\d+\$');
      await for (final entity in dbFile.parent.list()) {
        if (entity is File && pattern.hasMatch(_baseName(entity))) return true;
      }
      return false;
    } on Object catch (e, st) {
      _log.warning('listing failed files failed', e, st);
      return true;
    }
  }

  /// True from [requestRestore] until the swap is done: the marker stays until
  /// the copy exists, and the copy until it replaces db.sqlite. Background
  /// isolates must not open the file meanwhile.
  Future<bool> restorePending() async =>
      await _marker.exists() || await _restoring.exists();

  /// Never throws. Runs once per request: the marker is deleted before the
  /// swap, and on any error, so a restore that fails does not loop. The
  /// replaced file is kept aside as `failed-<ms>` and deleted like a
  /// snapshot. Returns true when a fresh start left no db.sqlite behind.
  Future<bool> applyPendingRestore(DateTime now) async {
    final temp = _restoring;
    final journal = File('${dbFile.path}-journal');
    File? movedDb;
    File? movedJournal;
    final failed = '${dbFile.path}.failed-${now.millisecondsSinceEpoch}';
    Future<void> moveAside() async {
      // A hot journal left next to the new file would be rolled into it.
      if (await journal.exists()) {
        movedJournal = await journal.rename('$failed-journal');
      }
      if (await dbFile.exists()) movedDb = await dbFile.rename(failed);
    }

    try {
      // A full copy only waits as `.restoring` once db.sqlite is moved aside,
      // so a crash between the two renames is finished here. Without it the
      // app would start empty and later delete the kept file.
      if (await temp.exists()) {
        if (await dbFile.exists()) {
          await temp.delete();
        } else {
          await temp.rename(dbFile.path);
        }
      }
      if (!await _marker.exists()) return false;
      final name = (await _marker.readAsString()).trim();
      if (name == _fresh) {
        // The marker keeps background isolates out until the file is gone;
        // a crash before its delete repeats a move that has nothing left to do.
        await moveAside();
        await _marker.delete();
        return true;
      }
      if (!_snapshotName.hasMatch(name)) {
        throw FormatException('not a snapshot name', name);
      }
      final snapshot = File('${dbFile.parent.path}/$name');
      await snapshot.copy(temp.path);
      await File('${snapshot.path}.tried').writeAsString('');
      await _marker.delete();
      await moveAside();
      await temp.rename(dbFile.path);
      return false;
    } on Object catch (e, st) {
      _log.warning('db snapshot restore failed', e, st);
      try {
        if (await _marker.exists()) await _marker.delete();
        if (await temp.exists()) await temp.delete();
        if (movedDb case final moved? when !await dbFile.exists()) {
          await moved.rename(dbFile.path);
        }
        if (movedJournal case final moved? when !await journal.exists()) {
          await moved.rename(journal.path);
        }
      } on Object catch (e, st) {
        _log.warning('undoing a failed restore failed', e, st);
      }
      return false;
    }
  }

  /// Not a valid snapshot name, so the two requests cannot be confused.
  static const _fresh = 'fresh';

  File get _marker => File('${dbFile.path}.restore');

  File get _restoring => File('${dbFile.path}.restoring');

  RegExp get _snapshotName =>
      RegExp('^${RegExp.escape(_name)}\\.pre-v(\\d+)\$');

  String get _name => _baseName(dbFile);

  String _baseName(FileSystemEntity e) => e.uri.pathSegments.last;

  Future<int> _readCount(File counter) async {
    if (!await counter.exists()) return 0;
    try {
      return int.parse(await counter.readAsString());
    } on Object catch (e) {
      // Counting again keeps the snapshot longer, never shorter.
      _log.warning('unreadable snapshot launch count, restarting it', e);
      return 0;
    }
  }

  String _snapshotPath(int version) => '${dbFile.path}.pre-v$version';

  bool _pending(int version) => version != 0 && version < schemaVersion;

  static int _userVersion(Database db) =>
      db.select('PRAGMA user_version').single.values.single as int;
}
