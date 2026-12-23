import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:smart_warranty/core/files/attachment_processor.dart';
import 'package:smart_warranty/features/attachments/domain/attachment.dart';
import 'package:smart_warranty/features/share_in/data/folder_shared_drop.dart';

import '../../support/attachment_fakes.dart';

void main() {
  late Directory root;
  final now = DateTime(2026, 12, 23, 9);
  late FolderSharedDrop drop;

  setUp(() {
    final tmp = Directory.systemTemp.createTempSync('shared_drop_test');
    addTearDown(() => tmp.deleteSync(recursive: true));
    root = Directory(p.join(tmp.path, 'shared_in'));
    drop = FolderSharedDrop(root, () => now);
  });

  String share(
    Map<String, List<int>> files, {
    Duration age = Duration.zero,
    int over = 0,
    String prefix = '',
  }) {
    final name =
        '$prefix${now.subtract(age).millisecondsSinceEpoch}_${over}_id';
    for (final MapEntry(:key, :value) in files.entries) {
      File(p.join(root.path, name, key))
        ..createSync(recursive: true)
        ..writeAsBytesSync(value);
    }
    return name;
  }

  final pdf = '%PDF-1.7 receipt'.codeUnits;

  test('is empty when nothing was ever shared', () async {
    expect(await drop.pending(), isEmpty);
  });

  test('lists shares oldest first, files in order, names restored', () async {
    share({'00_new.pdf': pdf});
    final old = share({
      '01_b.jpg': sampleJpg(),
      '00_12_a.pdf': pdf,
    }, age: const Duration(minutes: 5));
    final found = await drop.pending();
    expect(found, hasLength(2));
    expect(found.first.id, old);
    expect(found.first.files.map((f) => f.name), ['12_a.pdf', 'b.jpg']);
    expect(found.first.leftOut, 0);
  });

  test('skips unfinished, claimed and expired shares', () async {
    share({'00_a.pdf': pdf}, prefix: '.');
    share({'00_a.pdf': pdf}, age: const Duration(hours: 1));
    expect(await drop.pending(), isEmpty);
  });

  test('counts files it cannot take', () async {
    share({
      '00_ok.pdf': pdf,
      '01_empty.pdf': const [],
      '02_text.txt': 'hello, this is text'.codeUnits,
      '03_big.pdf': Uint8List(maxAttachmentBytes + 1)..setAll(0, pdf),
    }, over: 2);
    final batch = (await drop.pending()).single;
    expect(batch.files.map((f) => f.name), ['ok.pdf']);
    expect(batch.leftOut, 5);
  });

  test('a claimed share is no longer pending and is read once', () async {
    share({'00_a.pdf': pdf});
    final claimed = (await drop.claim((await drop.pending()).single))!;
    expect(await drop.pending(), isEmpty);
    final input = (await claimed.files.single.take())!;
    expect(input.name, 'a.pdf');
    expect(input.bytes, pdf);
    expect(input.source, AttachmentSource.shareIntent);
    expect(root.listSync(recursive: true).whereType<File>(), isEmpty);
    expect(await claimed.files.single.take(), isNull);
    await drop.discard(claimed);
    expect(root.listSync(), isEmpty);
  });

  test('claiming a share whose files are gone gives null', () async {
    share({'00_a.pdf': pdf});
    final batch = (await drop.pending()).single;
    root.deleteSync(recursive: true);
    expect(await drop.claim(batch), isNull);
    await drop.discard(batch);
  });

  test('discard removes the files', () async {
    share({'00_a.pdf': pdf});
    await drop.discard((await drop.pending()).single);
    expect(root.listSync(), isEmpty);
  });
}
