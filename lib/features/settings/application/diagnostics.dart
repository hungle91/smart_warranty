import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../core/providers.dart';
import '../../../core/settings_store.dart';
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
    required this.dataBytes,
  });

  final int scheduledReminders;

  /// Epoch milliseconds and the error type, or null when nothing failed.
  final ({DateTime at, String type})? lastSchedulerError;
  final int dataBytes;
}

({DateTime at, String type})? parseSchedulerError(String? raw) {
  if (raw == null) return null;
  final cut = raw.indexOf('|');
  final millis = int.tryParse(cut < 0 ? raw : raw.substring(0, cut));
  if (cut < 0 || millis == null) return null;
  return (
    at: DateTime.fromMillisecondsSinceEpoch(millis),
    type: raw.substring(cut + 1),
  );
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
  final error = await ref
      .read(settingsStoreProvider)
      .read(lastSchedulerErrorKey);
  return Diagnostics(
    scheduledReminders: scheduled.length,
    lastSchedulerError: parseSchedulerError(error),
    dataBytes: await directorySize(ref.read(appDataDirProvider)),
  );
});
