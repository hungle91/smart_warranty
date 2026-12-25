import 'dart:async';
import 'dart:io';

import '../../../core/utils/clock.dart';
import '../domain/auto_backup.dart';

/// A file that only one run can create. The app and a background job are two
/// isolates, at times two processes, and a file is what both can see.
///
/// The run that holds it touches the file every [beat]. A background job that
/// the system stops after its ten minutes never releases, but it stops
/// touching too: after [staleAfter] the file holds nobody back, so the app
/// can finish that backup the next time it is opened.
class FileAutoBackupLock implements AutoBackupLock {
  FileAutoBackupLock(
    this._file,
    this._clock, {
    this.beat = const Duration(seconds: 30),
    this.staleAfter = const Duration(minutes: 2),
  });

  final File _file;
  final Clock _clock;
  final Duration beat;
  final Duration staleAfter;
  Timer? _beating;

  @override
  Future<bool> take() async {
    try {
      if (await _file.exists() &&
          _clock().difference(await _file.lastModified()) > staleAfter) {
        await _file.delete();
      }
      await _file.create(recursive: true, exclusive: true);
    } on FileSystemException {
      return false;
    }
    _beating = Timer.periodic(beat, (_) async {
      try {
        await _file.setLastModified(_clock());
      } on FileSystemException {
        // Missing a beat only matters once several are missed.
      }
    });
    return true;
  }

  @override
  Future<void> release() async {
    final beating = _beating;
    if (beating == null) return;
    beating.cancel();
    _beating = null;
    try {
      await _file.delete();
    } on FileSystemException {
      // Goes stale by itself.
    }
  }
}
