import 'dart:convert';

import 'package:cryptography/cryptography.dart';

import '../domain/backup.dart';

/// Stands for what a backup of [data] would hold. Two runs with the same
/// digest have nothing new to write, whatever order the rows were read in.
/// [thumbnailsOnly] and [keyMark] are part of it: after a change of either,
/// the next backup is not the same file even when the data is.
Future<String> backupDigest(
  BackupData data, {
  required bool thumbnailsOnly,
  required String keyMark,
}) async {
  final sink = Sha256().newHashSink();
  void add(String text) => sink.add(utf8.encode('$text\n'));

  add('schema ${data.schemaVersion}');
  add('thumbnails $thumbnailsOnly');
  add('key $keyMark');
  for (final table in data.tables.keys.toList()..sort()) {
    add('table $table');
    for (final line in [...data.tables[table]!]..sort()) {
      add(line);
    }
  }
  sink.close();
  final hash = await sink.hash();
  return hash.bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}
