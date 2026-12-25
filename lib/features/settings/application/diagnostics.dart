import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../core/error_stamp.dart';
export '../../../core/error_stamp.dart' show ErrorStamp;
import '../../../core/providers.dart';
import '../../../core/settings_store.dart';
import '../../backup/domain/auto_backup.dart';
import '../../backup/providers.dart';
import '../../reminders/data/settings_schedule_ledger.dart';

/// Root folder of the database and attachments; null in tests.
final appDataDirProvider = Provider<Directory?>((ref) => null);

final appVersionProvider = FutureProvider<String>((ref) async {
  final info = await PackageInfo.fromPlatform();
  return '${info.version} (${info.buildNumber})';
});

class Diagnostics {
  const Diagnostics({
    required this.scheduledReminders,
    required this.lastSchedulerError,
    required this.lastAppError,
    this.autoBackupError,
    required this.dataBytes,
  });

  final int scheduledReminders;

  /// Null when nothing failed.
  final ErrorStamp? lastSchedulerError;
  final ErrorStamp? lastAppError;

  /// What automatic backups are failing on now, since when.
  final ErrorStamp? autoBackupError;
  final int dataBytes;
}

Future<int> directorySize(Directory? dir) async {
  if (dir == null || !await dir.exists()) return 0;
  var total = 0;
  await for (final entity in dir.list(recursive: true, followLinks: false)) {
    if (entity is File) total += await entity.length();
  }
  return total;
}

final diagnosticsProvider = FutureProvider.autoDispose<Diagnostics>((
  ref,
) async {
  final db = ref.watch(appDatabaseProvider);
  final scheduled = await SettingsScheduleLedger(db).read();
  final store = ref.read(settingsStoreProvider);
  final backups = (await ref.read(autoBackupStoreProvider).read()).state;
  return Diagnostics(
    scheduledReminders: scheduled.length,
    lastSchedulerError: parseErrorStamp(
      await store.read(lastSchedulerErrorKey),
    ),
    lastAppError: parseErrorStamp(await store.read(lastAppErrorKey)),
    // The kind of failure only: its message can hold the folder's address.
    autoBackupError: switch (backups) {
      AutoBackupState(:final failingSince?, :final problem?, :final detail) => (
        at: failingSince.toLocal(),
        type: '${problem.name}, ${detail.split(':').first}',
      ),
      _ => null,
    },
    dataBytes: await directorySize(ref.read(appDataDirProvider)),
  );
});
