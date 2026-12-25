import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/backup/domain/backup_folder.dart';
import 'package:smart_warranty/features/gallery/backup_folder_probe.dart';

import '../../support/backup_folder_fakes.dart';

void main() {
  late Directory dir;
  late BackupProbeFiles files;
  late FakeBackupFolder folder;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('probe');
    files = BackupProbeFiles(dir, dir);
    folder = FakeBackupFolder();
  });

  tearDown(() => dir.delete(recursive: true));

  Future<String> probe(DateTime now, {DateTime? scheduledAt}) => runBackupProbe(
    folder: folder,
    token: FakeBackupFolder.token,
    bytes: 3000,
    files: files,
    now: now,
    origin: 'test',
    scheduledAt: scheduledAt,
    askedSeconds: scheduledAt == null ? null : 60,
  );

  test('keeps its three newest files and leaves the others alone', () async {
    folder.files['SmartWarranty-20260101-000000-1.swbackup'] = 10;
    folder.files['${backupProbePrefix}20260101-000000.swbackup.part'] = 10;

    for (var minute = 0; minute < 5; minute++) {
      final line = await probe(DateTime(2026, 12, 25, 10, minute));
      expect(line, contains('(3000 B'));
      expect(line, contains('size ok'));
    }

    expect(folder.files.keys.toSet(), {
      'SmartWarranty-20260101-000000-1.swbackup',
      '${backupProbePrefix}20260101-000000.swbackup.part',
      '${backupProbePrefix}20261225-100200.swbackup',
      '${backupProbePrefix}20261225-100300.swbackup',
      '${backupProbePrefix}20261225-100400.swbackup',
    });
    expect(await files.log.readAsLines(), hasLength(5));
    expect(dir.listSync().whereType<File>().map((f) => f.path), [
      files.log.path,
    ]);
  });

  test('logs how long a background write waited', () async {
    final line = await probe(
      DateTime(2026, 12, 25, 10, 12),
      scheduledAt: DateTime(2026, 12, 25, 10),
    );

    expect(line, contains('waited 720 s (asked 60 s)'));
    expect(line, contains('1 of ours, removed 0'));
  });

  test('logs a failed write and cleans up after it', () async {
    folder.failure = const PermissionDeniedFailure('taken away');

    final line = await probe(DateTime(2026, 12, 25, 10));

    expect(line, contains('write failed: PermissionDeniedFailure: taken away'));
    expect(await files.log.readAsString(), '$line\n');
    expect(dir.listSync(), hasLength(1));
  });

  test('a file whose size differs is reported', () async {
    final short = _ShortFolder();

    final line = await runBackupProbe(
      folder: short,
      token: FakeBackupFolder.token,
      bytes: 3000,
      files: files,
      now: DateTime(2026, 12, 25, 10),
      origin: 'test',
    );

    expect(line, contains('size 0 is not 3000'));
  });
}

/// What a broken folder does: says the file is there, with nothing in it.
class _ShortFolder extends FakeBackupFolder {
  @override
  Future<Result<BackupFolderFile>> copyIn(
    String token,
    File source,
    String name,
  ) async => Ok(BackupFolderFile(name: name, bytes: 0));
}
