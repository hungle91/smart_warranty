import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:workmanager/workmanager.dart';

import '../../core/utils/result.dart';
import '../backup/data/platform_backup_folder.dart';
import '../backup/domain/backup_folder.dart';

const backupProbeTask = 'smart_warranty.backup_probe';
const backupProbePrefix = 'SmartWarranty-probe-';
const backupProbeKeep = 3;

/// What the backup folder lab keeps between runs: the picked folder and the
/// log that the app and the background job both add to.
class BackupProbeFiles {
  BackupProbeFiles(Directory support, this.temp)
    : token = File(p.join(support.path, 'backup_probe_folder')),
      log = File(p.join(support.path, 'backup_probe.log'));

  static Future<BackupProbeFiles> open() async => BackupProbeFiles(
    await getApplicationSupportDirectory(),
    await getTemporaryDirectory(),
  );

  final File token;
  final File log;
  final Directory temp;
}

/// Does once what an automatic backup will do: writes a file of [bytes] into
/// the folder, lists the folder and removes all but the newest
/// [backupProbeKeep] of its own files. Adds a line to the log, also when it
/// fails, and returns that line.
Future<String> runBackupProbe({
  required BackupFolder folder,
  required String token,
  required int bytes,
  required BackupProbeFiles files,
  required DateTime now,
  required String origin,
  DateTime? scheduledAt,
  int? askedSeconds,
}) async {
  final stamp = _stamp(now);
  final source = File(p.join(files.temp.path, 'backup_probe_$stamp.bin'));
  String outcome;
  try {
    await _fill(source, bytes);
    outcome = await _writeListPrune(
      folder,
      token,
      source,
      '$backupProbePrefix$stamp.swbackup',
      bytes,
    );
  } on Object catch (e) {
    outcome = 'failed: $e';
  } finally {
    try {
      if (await source.exists()) await source.delete();
    } on FileSystemException {
      // The temp folder is emptied on the next start.
    }
  }
  final waited = scheduledAt == null
      ? ''
      : ' waited ${now.difference(scheduledAt).inSeconds} s'
            '${askedSeconds == null ? '' : ' (asked $askedSeconds s)'},';
  final line = '${now.toIso8601String()} $origin:$waited $outcome';
  await files.log.writeAsString('$line\n', mode: FileMode.append, flush: true);
  return line;
}

Future<String> _writeListPrune(
  BackupFolder folder,
  String token,
  File source,
  String name,
  int bytes,
) async {
  final watch = Stopwatch()..start();
  final copied = await folder.copyIn(token, source, name);
  if (copied case Err(:final failure)) {
    return 'write failed: ${failureText(failure)}';
  }
  final took = watch.elapsedMilliseconds;
  final file = (copied as Ok<BackupFolderFile>).value;
  final size = switch (file.bytes) {
    null => 'size unknown',
    final n when n == bytes => 'size ok',
    final n => 'size $n is not $bytes',
  };
  final wrote = 'wrote ${file.name} ($bytes B, $took ms, $size)';

  final listed = await folder.list(token);
  if (listed case Err(:final failure)) {
    return '$wrote, list failed: ${failureText(failure)}';
  }
  final own = probeFilesIn((listed as Ok<List<BackupFolderFile>>).value);
  var removed = 0;
  for (final old in own.take(max(0, own.length - backupProbeKeep))) {
    if (await folder.delete(token, old) is Ok) removed++;
  }
  return '$wrote, ${own.length} of ours, removed $removed';
}

/// Complete files the probe wrote, oldest first: the name carries the time.
List<String> probeFilesIn(List<BackupFolderFile> files) => [
  for (final f in files)
    if (f.name.startsWith(backupProbePrefix) && f.name.endsWith('.swbackup'))
      f.name,
]..sort();

String failureText(AppFailure failure) =>
    '${failure.runtimeType}: ${failure.message}';

String _stamp(DateTime t) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${t.year}${two(t.month)}${two(t.day)}-'
      '${two(t.hour)}${two(t.minute)}${two(t.second)}';
}

Future<void> _fill(File file, int bytes) async {
  final sink = file.openWrite();
  final chunk = Uint8List(1024 * 1024);
  for (var left = bytes; left > 0; left -= chunk.length) {
    sink.add(left >= chunk.length ? chunk : Uint8List(left));
  }
  await sink.close();
}

/// Asks for one probe from a background job, as the app will ask for an
/// automatic backup: not while the battery is low, and a newer request
/// replaces a waiting one.
Future<void> scheduleBackupProbe({
  required String token,
  required Duration delay,
  required int bytes,
  required DateTime now,
}) => Workmanager().registerOneOffTask(
  backupProbeTask,
  backupProbeTask,
  initialDelay: delay,
  constraints: Constraints(requiresBatteryNotLow: true),
  existingWorkPolicy: ExistingWorkPolicy.replace,
  inputData: {
    'token': token,
    'bytes': bytes,
    'scheduledAt': now.toIso8601String(),
    'askedSeconds': delay.inSeconds,
  },
);

/// The background job's side of [scheduleBackupProbe].
Future<void> runBackupProbeTask(Map<String, dynamic>? input) async {
  final token = input?['token'] as String?;
  if (token == null) return;
  await runBackupProbe(
    folder: const PlatformBackupFolder(),
    token: token,
    bytes: input?['bytes'] as int? ?? 1024 * 1024,
    files: await BackupProbeFiles.open(),
    now: DateTime.now(),
    origin: 'background',
    scheduledAt: DateTime.tryParse(input?['scheduledAt'] as String? ?? ''),
    askedSeconds: input?['askedSeconds'] as int?,
  );
}
