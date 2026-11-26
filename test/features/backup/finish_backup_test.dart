import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/backup/application/finish_backup.dart';
import 'package:smart_warranty/features/backup/domain/backup.dart';

import '../../support/fakes.dart';

class _Saver implements BackupSaver {
  _Saver(this.result);

  final Result<String?> result;
  final saved = <String>[];

  @override
  Future<Result<String?>> save(File file, String fileName) async {
    expect(file.existsSync(), isTrue);
    saved.add(fileName);
    return result;
  }
}

void main() {
  late Directory tmp;
  late File file;
  late FakeSettingsStore settings;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('finish_backup');
    file = File('${tmp.path}/b.swbackup')..writeAsStringSync('x');
    settings = FakeSettingsStore();
  });
  tearDown(() => tmp.delete(recursive: true));

  FinishBackup finish(BackupSaver saver) => FinishBackup(
    saver: saver,
    settings: settings,
    clock: () => DateTime.utc(2026, 6, 15, 10),
  );

  test(
    'a saved backup records the time and keeps the temp file to share',
    () async {
      final saver = _Saver(const Ok('content://x/b.swbackup'));
      final r = await finish(saver)(BackupReady(file.path));
      expect((r as Ok<String?>).value, 'content://x/b.swbackup');
      expect(saver.saved, ['b.swbackup']);
      expect(settings.written[backupLastAtKey], '2026-06-15T10:00:00.000Z');
      expect(file.existsSync(), isTrue);
    },
  );

  test('backing out of the picker records nothing', () async {
    final r = await finish(_Saver(const Ok(null)))(BackupReady(file.path));
    expect((r as Ok<String?>).value, isNull);
    expect(settings.written, isEmpty);
    expect(file.existsSync(), isTrue);
  });

  test('discard removes a backup that was not saved', () async {
    final finish0 = finish(_Saver(const Ok(null)));
    await finish0(BackupReady(file.path));
    await finish0.discard(BackupReady(file.path));
    expect(file.existsSync(), isFalse);
  });

  test(
    'a failed save records nothing and keeps the file for a retry',
    () async {
      final r = await finish(_Saver(const Err(UnknownFailure('disk'))))(
        BackupReady(file.path),
      );
      expect(r, isA<Err<String?>>());
      expect(settings.written, isEmpty);
      expect(file.existsSync(), isTrue);
    },
  );
}
