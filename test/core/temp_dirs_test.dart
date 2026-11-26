import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:smart_warranty/core/files/temp_dirs.dart';

void main() {
  late Directory tmp;
  late Directory dir;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('temp_dirs_test');
    dir = Directory(p.join(tmp.path, 'exports'));
  });

  tearDown(() => tmp.deleteSync(recursive: true));

  File fileIn(String name) =>
      File(p.join(dir.path, name))..createSync(recursive: true);

  test('cleanDir empties the folder and ignores a missing one', () async {
    await cleanDir(dir);
    fileIn('a.pdf');
    fileIn('sub/b.zip');
    await cleanDir(dir);
    expect(dir.listSync(), isEmpty);
  });

  test('cleanDir with olderThan keeps files changed since', () async {
    final now = DateTime.now();
    fileIn('old.pdf')
        .setLastModifiedSync(now.subtract(const Duration(hours: 2)));
    fileIn('new.pdf');
    await cleanDir(dir, olderThan: now.subtract(const Duration(hours: 1)));
    expect(dir.listSync().map((e) => p.basename(e.path)), ['new.pdf']);
  });

  test('cleanStale removes only copies older than staleTempAge', () async {
    final now = DateTime.now();
    final temp = TempDirs(tmp);
    File(p.join(temp.restore.path, 'old.zip'))
      ..createSync(recursive: true)
      ..setLastModifiedSync(now.subtract(staleTempAge * 2));
    File(p.join(temp.attachmentCache.path, 'new.jpg'))
        .createSync(recursive: true);
    await temp.cleanStale(now);
    expect(temp.restore.listSync(), isEmpty);
    expect(temp.attachmentCache.listSync(), hasLength(1));
  });

  test('TempDirs lists every folder that may hold plaintext', () {
    final dirs = TempDirs(tmp);
    expect(dirs.all.map((d) => p.basename(d.path)), [
      'attachment_cache',
      'exports',
      'backups',
      'restore',
    ]);
  });
}
