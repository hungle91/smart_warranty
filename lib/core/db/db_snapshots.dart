import 'dart:io';

import 'package:logging/logging.dart';
import 'package:sqlite3/sqlite3.dart';

final _log = Logger('DbSnapshots');

/// Design section 4.4. N in `db.sqlite.pre-v<N>` is the version being left.
class DbSnapshots {
  DbSnapshots(this.dbFile, {required this.schemaVersion});

  static const keepForLaunches = 3;

  final File dbFile;
  final int schemaVersion;

  /// Must run before Drift opens the file. Never throws: a failed snapshot
  /// must not stop the migration.
  Future<void> takeBeforeMigration() async {
    try {
      if (!await dbFile.exists()) return;
      final version = _readVersion();
      if (version == 0 || version >= schemaVersion) return;
      final target = File(_snapshotPath(version));
      if (await target.exists()) return;
      // The UI isolate and a background isolate can both get here.
      final temp = File(
        '${target.path}.${DateTime.now().microsecondsSinceEpoch}.tmp',
      );
      try {
        await dbFile.copy(temp.path);
        await temp.rename(target.path);
      } on Object {
        if (await temp.exists()) await temp.delete();
        rethrow;
      }
    } on Object catch (e, st) {
      _log.warning('db snapshot failed', e, st);
    }
  }

  /// The count lives in a sidecar file because a failed migration leaves the
  /// app on an in-memory database.
  Future<void> recordSuccessfulStart() async {
    try {
      final pattern = RegExp('^${RegExp.escape(_name)}\\.pre-v\\d+\$');
      await for (final entity in dbFile.parent.list()) {
        if (entity is! File || !pattern.hasMatch(_baseName(entity))) continue;
        final counter = File('${entity.path}.launches');
        final count = await _readCount(counter) + 1;
        if (count >= keepForLaunches) {
          await entity.delete();
          if (await counter.exists()) await counter.delete();
        } else {
          await counter.writeAsString('$count');
        }
      }
    } on Object catch (e, st) {
      _log.warning('db snapshot cleanup failed', e, st);
    }
  }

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

  int _readVersion() {
    final db = sqlite3.open(dbFile.path);
    try {
      db.execute('PRAGMA busy_timeout = 5000');
      return db.select('PRAGMA user_version').single.values.single as int;
    } finally {
      db.close();
    }
  }
}
