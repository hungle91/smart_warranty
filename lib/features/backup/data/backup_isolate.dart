import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/services.dart' show RootIsolateToken;

import '../../../core/crypto/backup_cipher.dart';
import '../../../core/crypto/backup_key.dart';
import '../../../core/crypto/native_kdf.dart';
import '../domain/backup.dart';
import 'zip_stream_writer.dart';

class BackupInit {
  const BackupInit({
    this.password,
    this.key,
    required this.iterations,
    required this.outputPath,
    required this.createdAt,
    required this.maxEntries,
    required this.replyTo,
    required this.data,
    required this.reader,
    required this.appVersion,
    required this.attachmentsIncluded,
    this.token,
  }) : assert((password == null) != (key == null));

  /// What the backup is keyed from, or null when [key] is given.
  final String? password;

  /// A key made earlier, for a backup that nobody is there to type a
  /// password for.
  final BackupKey? key;
  final int iterations;
  final String outputPath;
  final DateTime createdAt;
  final int maxEntries;
  final SendPort replyTo;
  final BackupData data;

  /// Null when [data] lists no files.
  final BackupFileReader? reader;
  final String appVersion;
  final bool attachmentsIncluded;

  /// Lets the worker use the platform's PBKDF2.
  final RootIsolateToken? token;
}

/// Stop now: close the file, delete the partial one and exit.
class BackupAbort {
  const BackupAbort();
}

class BackupAborted implements Exception {
  const BackupAborted();
}

class BackupWritten {
  const BackupWritten({required this.skippedFiles});

  /// Attachment files that could not be read and are not in the backup.
  final int skippedFiles;
}

class BackupWriteFailed {
  const BackupWriteFailed({
    required this.message,
    this.storageFull = false,
    this.tooLarge = false,
  });

  final bool storageFull;
  final bool tooLarge;
  final String message;
}

const _noSpaceCodes = {28, 112};

bool isOutOfSpace(Object e) =>
    e is FileSystemException && _noSpaceCodes.contains(e.osError?.errorCode);

/// Worker entry point. It reads and decrypts the attachments, hashes them,
/// builds the ZIP and encrypts it, all here: an attachment's bytes never
/// cross to the main isolate. Each step is pulled by the file write, so the
/// worker never reads ahead of the disk. It reports a [BackupProgress] per
/// entry, then [BackupWritten] or [BackupWriteFailed].
Future<void> backupIsolateMain(BackupInit init) async {
  final commands = ReceivePort();
  var aborted = false;
  commands.listen((message) {
    if (message is BackupAbort) aborted = true;
  });
  init.replyTo.send(commands.sendPort);

  final data = init.data;
  final zip = ZipStreamWriter(
    modified: init.createdAt,
    maxEntries: init.maxEntries,
  );
  final total = data.entryCount;
  var done = 0;
  var skipped = 0;
  void progress() => init.replyTo.send(BackupProgress(++done, total));

  Stream<List<int>> zipPieces() async* {
    Stream<List<int>> small(String name, List<int> bytes) async* {
      if (aborted) throw const BackupAborted();
      yield zip.begin(name);
      if (bytes.isNotEmpty) yield zip.add(bytes);
      yield zip.end();
      progress();
    }

    for (final table in data.tables.entries) {
      final text = table.value.isEmpty ? '' : '${table.value.join('\n')}\n';
      yield* small('data/${table.key}.jsonl', utf8.encode(text));
    }

    final files = <Map<String, Object>>[];
    for (final file in data.files) {
      final pieces = StreamIterator(_open(init.reader!, file));
      try {
        bool more;
        try {
          more = await pieces.moveNext();
        } on Object {
          // Not readable at all: left out and counted. A failure after the
          // first piece cannot be taken back, so it fails the whole backup.
          skipped++;
          progress();
          continue;
        }
        final hash = Sha256().newHashSink();
        var size = 0;
        yield zip.begin('files/${file.id}');
        while (more) {
          if (aborted) throw const BackupAborted();
          final piece = pieces.current;
          hash.add(piece);
          size += piece.length;
          yield zip.add(piece);
          more = await pieces.moveNext();
        }
        yield zip.end();
        hash.close();
        files.add({
          'id': file.id,
          'path': 'files/${file.id}',
          'sha256': _hex((await hash.hash()).bytes),
          'size': size,
          'thumbnail': file.thumbnail,
        });
        progress();
      } finally {
        await pieces.cancel();
      }
    }

    final manifest = backupManifest(
      data: data,
      appVersion: init.appVersion,
      createdAt: init.createdAt,
      attachmentsIncluded: init.attachmentsIncluded,
      files: files,
    );
    yield* small(
      'manifest.json',
      utf8.encode(const JsonEncoder.withIndent('  ').convert(manifest)),
    );
    yield zip.finish();
  }

  final part = File('${init.outputPath}.part');
  IOSink? sink;
  try {
    final cipher = BackupCipher(
      iterations: init.iterations,
      nativeKdf: enableNativeKdf(init.token),
    );
    final key = init.key;
    final sealed = key == null
        ? cipher.encrypt(zipPieces(), init.password!)
        : cipher.encryptWithKey(zipPieces(), key);
    await for (final bytes in sealed) {
      // Opened with the first bytes, which only come after the key is made:
      // a worker stopped during that long step has no file to leave behind.
      sink ??= part.openWrite();
      sink.add(bytes);
      await sink.flush();
    }
    await sink?.close();
    sink = null;
    await part.rename(init.outputPath);
    init.replyTo.send(BackupWritten(skippedFiles: skipped));
  } catch (e) {
    try {
      await sink?.close();
    } on Object {
      // The partial file is removed next.
    }
    try {
      if (await part.exists()) await part.delete();
    } on FileSystemException {
      // The caller removes whatever is left.
    }
    init.replyTo.send(
      BackupWriteFailed(
        storageFull: isOutOfSpace(e),
        tooLarge: e is ZipLimitException,
        message: e.toString(),
      ),
    );
  } finally {
    commands.close();
  }
}

/// A reader that throws instead of returning a stream fails like one whose
/// stream does.
Stream<List<int>> _open(BackupFileReader reader, BackupFileRef file) async* {
  yield* reader.open(file);
}

String _hex(List<int> bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
