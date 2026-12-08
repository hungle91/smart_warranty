import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

import '../../../core/files/attachment_processor.dart';
import '../../../core/utils/isolate_inbox.dart';

/// Reads entries of one ZIP on a worker that parses the central directory
/// once, so the file reads and the inflate stay off the UI thread.
class ZipEntryReader {
  ZipEntryReader._(this._isolate, this._command, this._replies, this._inbox);

  final Isolate _isolate;
  final SendPort _command;
  final ReceivePort _replies;
  final IsolateInbox _inbox;
  var _stopped = false;

  static Future<ZipEntryReader> open(String path) async {
    final replies = ReceivePort();
    final inbox = IsolateInbox();
    replies.listen(inbox.add);
    final isolate = await Isolate.spawn(
      _zipWorkerMain,
      (path, replies.sendPort),
      onError: replies.sendPort,
      onExit: replies.sendPort,
    );
    final first = await inbox.next();
    if (first is! SendPort) {
      isolate.kill(priority: Isolate.immediate);
      replies.close();
      throw StateError('ZIP could not be opened: $first');
    }
    return ZipEntryReader._(isolate, first, replies, inbox);
  }

  /// The entry's bytes, or null when it is missing, over
  /// [maxAttachmentBytes] or cannot be inflated. Throws once the worker is
  /// gone.
  Future<Uint8List?> read(String name) async {
    if (_stopped) throw StateError('ZIP reader is closed');
    _command.send(name);
    final reply = await _inbox.next();
    if (reply is TransferableTypedData) {
      return reply.materialize().asUint8List();
    }
    if (reply is _Missing) return null;
    _stop();
    throw StateError('ZIP worker stopped: $reply');
  }

  Future<void> close() async {
    if (_stopped) return;
    _command.send(null);
    // The worker closes the file before it exits; a file left open could not
    // be deleted on Windows.
    final exited = await _inbox
        .next()
        .then((message) => message == null)
        .timeout(const Duration(seconds: 5), onTimeout: () => false);
    if (!exited) _isolate.kill(priority: Isolate.immediate);
    _stop();
  }

  @visibleForTesting
  Future<void> debugKill() async {
    final exited = ReceivePort();
    _isolate.addOnExitListener(exited.sendPort);
    _isolate.kill(priority: Isolate.immediate);
    await exited.first;
    exited.close();
  }

  void _stop() {
    _stopped = true;
    _replies.close();
    _inbox.close();
  }
}

/// The entry is missing, too large or unreadable; the file is skipped.
class _Missing {
  const _Missing();
}

void _zipWorkerMain((String, SendPort) init) {
  final (path, reply) = init;
  final input = InputFileStream(path);
  final Archive archive;
  try {
    archive = ZipDecoder().decodeStream(input);
  } catch (e) {
    input.closeSync();
    reply.send('$e');
    return;
  }
  final commands = ReceivePort();
  reply.send(commands.sendPort);
  commands.listen((name) {
    if (name is! String) {
      commands.close();
      input.closeSync();
      Isolate.exit();
    }
    reply.send(_entry(archive, name));
  });
}

Object _entry(Archive archive, String name) {
  try {
    final file = archive.findFile(name);
    if (file == null || file.size > maxAttachmentBytes) return const _Missing();
    final bytes = file.readBytes();
    return bytes == null
        ? const _Missing()
        : TransferableTypedData.fromList([bytes]);
  } catch (_) {
    return const _Missing();
  }
}
