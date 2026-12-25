import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:smart_warranty/core/files/temp_dirs.dart';
import 'package:smart_warranty/features/settings/application/data_wiper.dart';

void main() {
  late Directory root;
  late Directory data;
  late Directory temp;
  late List<String> calls;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('wipe');
    data = Directory(p.join(root.path, 'data'))..createSync();
    temp = Directory(p.join(root.path, 'tmp'))..createSync();
    for (final f in [
      'db.sqlite',
      'db.sqlite-wal',
      'db.sqlite.pre-v4',
      'keep.txt',
    ]) {
      File(p.join(data.path, f)).writeAsStringSync('x');
    }
    for (final d in DataWiper.attachmentDirs) {
      Directory(p.join(data.path, d)).createSync();
      File(p.join(data.path, d, 'a.enc')).writeAsStringSync('x');
    }
    File(p.join(temp.path, 'e.pdf')).writeAsStringSync('x');
    calls = [];
  });

  tearDown(() => root.delete(recursive: true));

  DataWiper wiper({
    bool failKey = false,
    bool failAutoBackup = false,
    List<Directory>? tempDirs,
  }) => DataWiper(
    dataDir: data,
    tempDirs: tempDirs ?? [temp],
    cancelNotifications: () async => calls.add('notifications'),
    cancelDailyJob: () async => calls.add('job'),
    forgetAutoBackup: () async {
      calls.add('auto backup');
      if (failAutoBackup) throw StateError('keystore');
    },
    closeDb: () async => calls.add('close'),
    deleteKey: () async {
      calls.add('key');
      if (failKey) throw StateError('keystore');
    },
  );

  test('removes the database, files, temp data and the key', () async {
    expect(await wiper()(), isTrue);
    expect(calls, ['notifications', 'job', 'auto backup', 'close', 'key']);
    expect(data.listSync().map((e) => p.basename(e.path)).toList(), [
      'keep.txt',
    ]);
    expect(temp.existsSync(), isFalse);
  });

  test('erases share_plus and picker copies kept in TempDirs', () async {
    final dirs = TempDirs(temp);
    final shared = File(p.join(dirs.sharePlus.path, 'r.pdf'))
      ..createSync(recursive: true);
    final picked = File(p.join(dirs.filePicker.path, 'uuid', 'a.csv'))
      ..createSync(recursive: true);
    expect(await wiper(tempDirs: dirs.all)(), isTrue);
    expect(shared.existsSync(), isFalse);
    expect(picked.existsSync(), isFalse);
  });

  test('reports failure when the key cannot be deleted', () async {
    expect(await wiper(failKey: true)(), isFalse);
    expect(Directory(p.join(data.path, 'attachments')).existsSync(), isFalse);
  });

  test('forgets automatic backups while the database can still say where '
      'they went', () async {
    expect(await wiper()(), isTrue);
    expect(calls.indexOf('auto backup'), lessThan(calls.indexOf('close')));
  });

  test('a backup key that stays behind is reported', () async {
    expect(await wiper(failAutoBackup: true)(), isFalse);
    expect(File(p.join(data.path, 'db.sqlite')).existsSync(), isFalse);
  });

  test(
    'still erases files but reports failure when cancelling fails',
    () async {
      final w = DataWiper(
        dataDir: data,
        tempDirs: [temp],
        cancelNotifications: () async => throw StateError('plugin'),
        cancelDailyJob: () async => throw StateError('job'),
        forgetAutoBackup: () async {},
        closeDb: () async {},
        deleteKey: () async {},
      );
      expect(await w(), isFalse);
      expect(File(p.join(data.path, 'db.sqlite')).existsSync(), isFalse);
    },
  );
}
