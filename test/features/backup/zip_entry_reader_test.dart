import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/files/attachment_processor.dart';
import 'package:smart_warranty/features/backup/data/zip_entry_reader.dart';

void main() {
  late Directory tmp;

  setUp(() async => tmp = await Directory.systemTemp.createTemp('zip_reader'));
  tearDown(() => tmp.delete(recursive: true));

  Future<String> zipOf(Map<String, List<int>> entries) async {
    final archive = Archive();
    for (final e in entries.entries) {
      archive.addFile(ArchiveFile(e.key, e.value.length, e.value));
    }
    final file = File('${tmp.path}/backup.zip');
    await file.writeAsBytes(ZipEncoder().encode(archive));
    return file.path;
  }

  test('reads each entry from one open archive', () async {
    final reader = await ZipEntryReader.open(
      await zipOf({
        'files/a': [1, 2, 3],
        'files/b': [4, 5],
      }),
    );
    addTearDown(reader.close);
    expect(await reader.read('files/b'), [4, 5]);
    expect(await reader.read('files/a'), [1, 2, 3]);
  });

  test('a missing entry is null', () async {
    final reader = await ZipEntryReader.open(
      await zipOf({
        'files/a': [1],
      }),
    );
    addTearDown(reader.close);
    expect(await reader.read('files/z'), isNull);
  });

  test('an entry over the attachment cap is null', () async {
    final reader = await ZipEntryReader.open(
      await zipOf({'files/big': Uint8List(maxAttachmentBytes + 1)}),
    );
    addTearDown(reader.close);
    expect(await reader.read('files/big'), isNull);
  });

  test('reading after close fails instead of waiting', () async {
    final reader = await ZipEntryReader.open(
      await zipOf({
        'files/a': [1],
      }),
    );
    await reader.close();
    await expectLater(reader.read('files/a'), throwsStateError);
  });

  test('reading after the worker died fails instead of waiting', () async {
    final dir = await Directory.systemTemp.createTemp('zip_reader_killed');
    // A killed worker never closes the file, and Windows will not delete an
    // open file.
    addTearDown(() => dir.delete(recursive: true).catchError((_) => dir));
    final path = '${dir.path}/backup.zip';
    File(path).writeAsBytesSync(
      ZipEncoder().encode(Archive()..addFile(ArchiveFile('files/a', 1, [1]))),
    );
    final reader = await ZipEntryReader.open(path);
    addTearDown(reader.close);
    await reader.debugKill();
    await expectLater(reader.read('files/a'), throwsStateError);
  });
}
