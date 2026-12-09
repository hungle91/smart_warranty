import 'dart:io';

import 'package:sqlite3/sqlite3.dart';

const busyWaitTimeout = Duration(seconds: 5);

/// How long a migration, or the snapshot before it, waits for the write lock:
/// it may queue behind another isolate's whole write.
const migrationLockWait = Duration(seconds: 30);

/// Replaces `PRAGMA busy_timeout`: SQLite's own handler adds up the sleeps it
/// asked for instead of measuring them, and on Linux those sleeps end early,
/// so 5 s became about 60 ms (issue #81). This one waits on the clock.
/// It blocks the calling isolate while it waits, as SQLite's handler does.
void installBusyWait(Database db, {Duration timeout = busyWaitTimeout}) {
  final waited = Stopwatch();
  db.busyHandler = (count) {
    if (count == 0) waited.reset();
    waited.start();
    if (waited.elapsed >= timeout) return false;
    sleep(const Duration(milliseconds: 20));
    return true;
  };
}
