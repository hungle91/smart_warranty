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

  File rootFile(String name, {Duration age = Duration.zero}) =>
      File(p.join(tmp.path, name))
        ..createSync(recursive: true)
        ..setLastModifiedSync(DateTime.now().subtract(age));

  List<String> rootNames() =>
      tmp.listSync().map((e) => p.basename(e.path)).toList()..sort();

  const uuid = '0b8f3a52-9c1e-4d2a-8f61-3c2e9a7b1d40';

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

  test(
    'cleanStale removes old image_picker copies at the cache root',
    () async {
      rootFile('${uuid}123456789.jpg');
      File(p.join(tmp.path, uuid, 'receipt.jpg')).createSync(recursive: true);
      rootFile('notes.txt');
      final later = DateTime.now().add(staleTempAge * 2);
      await TempDirs(tmp).cleanStale(later);
      expect(rootNames(), ['notes.txt']);
    },
  );

  test(
    'cleanStale keeps young image_picker copies for retrieveLostData',
    () async {
      final young = '${uuid}42.jpg';
      rootFile(young);
      await TempDirs(tmp).cleanStale(DateTime.now());
      expect(rootNames(), [young]);
    },
  );

  test(
    'cleanOnStart empties every folder but keeps young picker copies',
    () async {
      final temp = TempDirs(tmp);
      File(p.join(temp.sharePlus.path, 'r.pdf')).createSync(recursive: true);
      File(p.join(temp.filePicker.path, uuid, 'a.csv'))
          .createSync(recursive: true);
      final young = '${uuid}7.jpg';
      rootFile(young);
      rootFile('${uuid}8.jpg', age: staleTempAge * 2);
      await temp.cleanOnStart(DateTime.now());
      for (final d in temp.all) {
        expect(d.existsSync() ? d.listSync() : const [], isEmpty);
      }
      expect(rootNames().where((n) => n.endsWith('.jpg')), [young]);
    },
  );

  test('cleanOnStart keeps shared files the user has not decided on', () async {
    final temp = TempDirs(tmp);
    void share(String name) =>
        File(p.join(temp.sharedIn.path, name, '00_a.pdf'))
            .createSync(recursive: true);
    share('1_0_new');
    share('${claimedSharePrefix}2_0_taken');
    await temp.cleanOnStart(DateTime.now());
    expect(temp.sharedIn.listSync().map((e) => p.basename(e.path)), [
      '1_0_new',
    ]);
    await temp.cleanOnStart(DateTime.now().add(staleTempAge * 2));
    expect(temp.sharedIn.listSync(), isEmpty);
  });

  test(
    'cleanOnStart leaves an automatic backup that is being written',
    () async {
      final temp = TempDirs(tmp);
      final running = File(p.join(temp.autoBackup.path, 'now.swbackup.part'))
        ..createSync(recursive: true);
      final left = File(p.join(temp.autoBackup.path, 'old.swbackup'))
        ..createSync()
        ..setLastModifiedSync(DateTime.now().subtract(staleTempAge * 2));
      final manual = File(p.join(temp.backups.path, 'a.swbackup'))
        ..createSync(recursive: true);

      await temp.cleanOnStart(DateTime.now());

      expect(running.existsSync(), isTrue);
      expect(left.existsSync(), isFalse);
      expect(manual.existsSync(), isFalse);
    },
  );

  test('TempDirs lists every folder that may hold plaintext', () {
    final dirs = TempDirs(tmp);
    expect(dirs.all.map((d) => p.basename(d.path)), [
      'attachment_cache',
      'exports',
      'backups',
      'auto_backup',
      'restore',
      'ocr',
      'share_plus',
      'file_picker',
      'shared_in',
    ]);
  });

  group('deletePickedCopy', () {
    test('removes the copy and the folder the plugin made for it', () async {
      final picker = TempDirs(tmp).filePicker;
      final copy = File(p.join(picker.path, uuid, 'a.pdf'))
        ..createSync(recursive: true);
      await TempDirs(tmp).deletePickedCopy(copy.path);
      expect(copy.existsSync(), isFalse);
      expect(Directory(p.join(picker.path, uuid)).existsSync(), isFalse);
      expect(picker.existsSync(), isTrue);
    });

    test('removes a copy at the cache root and leaves the root', () async {
      final copy = rootFile('${uuid}1.jpg');
      await TempDirs(tmp).deletePickedCopy(copy.path);
      expect(copy.existsSync(), isFalse);
      expect(tmp.existsSync(), isTrue);
    });

    test('leaves a file outside the cache alone', () async {
      final outside = Directory.systemTemp.createTempSync('outside');
      addTearDown(() => outside.deleteSync(recursive: true));
      final f = File(p.join(outside.path, 'keep.pdf'))..createSync();
      await TempDirs(tmp).deletePickedCopy(f.path);
      expect(f.existsSync(), isTrue);
    });

    test(
      'compares resolved paths, as file_picker returns canonical ones',
      () async {
        final link = Link(
          p.join(Directory.systemTemp.path, 'cache_link_${tmp.hashCode}'),
        );
        try {
          link.createSync(tmp.path);
        } on FileSystemException {
          markTestSkipped('symlinks need extra rights here');
          return;
        }
        addTearDown(link.deleteSync);
        final copy = File(p.join(tmp.path, 'file_picker', uuid, 'a.pdf'))
          ..createSync(recursive: true);
        await TempDirs(Directory(link.path)).deletePickedCopy(copy.path);
        expect(copy.existsSync(), isFalse);
      },
    );

    test('ignores a missing file', () async {
      await TempDirs(tmp).deletePickedCopy(p.join(tmp.path, 'gone.jpg'));
    });
  });
}
