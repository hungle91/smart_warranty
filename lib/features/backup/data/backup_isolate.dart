import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/services.dart' show RootIsolateToken;

import '../../../core/crypto/backup_cipher.dart';
import '../../../core/crypto/native_kdf.dart';
import '../../../core/utils/isolate_inbox.dart';
import 'zip_stream_writer.dart';

class BackupInit {
  const BackupInit({
    required this.password,
    required this.iterations,
    required this.outputPath,
    required this.modified,
    required this.maxEntries,
    required this.replyTo,
    this.token,
  });

  final String password;
  final int iterations;
  final String outputPath;
  final DateTime modified;
  final int maxEntries;
  final SendPort replyTo;

  /// Lets the worker use the platform's PBKDF2.
  final RootIsolateToken? token;
}

class BackupEntryStart {
  const BackupEntryStart(this.name);

  final String name;
}

class BackupChunk {
  const BackupChunk(this.bytes);

  final Uint8List bytes;
}

class BackupEntryEnd {
  const BackupEntryEnd();
}

class BackupFinish {
  const BackupFinish();
}

/// Stop now: close the file, delete the partial one and exit.
class BackupAbort {
  const BackupAbort();
}

class BackupAborted implements Exception {
  const BackupAborted();
}

/// The worker took one message and wants the next.
class BackupAck {
  const BackupAck();
}

class BackupWritten {
  const BackupWritten();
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

/// Worker entry point. It builds the ZIP and encrypts it as the messages
/// arrive, and answers each one with [BackupAck] only once the pipeline has
/// asked for more, so the sender never gets ahead of the disk.
Future<void> backupIsolateMain(BackupInit init) async {
  final commands = ReceivePort();
  final inbox = IsolateInbox();
  commands.listen(inbox.add);
  init.replyTo.send(commands.sendPort);

  final zip = ZipStreamWriter(
    modified: init.modified,
    maxEntries: init.maxEntries,
  );

  Stream<List<int>> zipPieces() async* {
    while (true) {
      final message = await inbox.next();
      switch (message) {
        case BackupEntryStart(:final name):
          yield zip.begin(name);
        case BackupChunk(:final bytes):
          yield zip.add(bytes);
        case BackupEntryEnd():
          yield zip.end();
        case BackupFinish():
          yield zip.finish();
          return;
        case BackupAbort():
          throw const BackupAborted();
        default:
          throw StateError('backup worker got $message');
      }
      init.replyTo.send(const BackupAck());
    }
  }

  final part = File('${init.outputPath}.part');
  IOSink? sink;
  try {
    await for (final bytes in BackupCipher(
      iterations: init.iterations,
      nativeKdf: enableNativeKdf(init.token),
    ).encrypt(zipPieces(), init.password)) {
      // Opened with the first bytes, which only come after the key is made:
      // a worker stopped during that long step has no file to leave behind.
      sink ??= part.openWrite();
      sink.add(bytes);
      await sink.flush();
    }
    await sink?.close();
    sink = null;
    await part.rename(init.outputPath);
    init.replyTo.send(const BackupWritten());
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
