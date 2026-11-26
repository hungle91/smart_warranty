import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:path/path.dart' as p;

import '../../../core/crypto/backup_cipher.dart';
import '../../../core/crypto/native_kdf.dart';
import '../../../core/files/device_storage.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/isolate_inbox.dart';
import '../../../core/utils/result.dart';
import '../data/backup_isolate.dart';
import '../data/drift_backup_source.dart';
import '../data/zip_stream_writer.dart';
import '../domain/backup.dart';

class BackupWriter {
  BackupWriter({
    required this.source,
    required this.dir,
    required this.storage,
    required this.clock,
    this.appVersion = 'dev',
    this.iterations = BackupCipher.defaultIterations,
    this.maxEntries = ZipStreamWriter.maxZipEntries,
    this.openFailure,
  });

  static const _pieceSize = 64 * 1024;
  static const _spaceMargin = 8 * 1024 * 1024;

  final BackupSource source;
  final Directory dir;
  final DeviceStorage storage;
  final Clock clock;
  final String appVersion;
  final int iterations;
  final int maxEntries;

  /// Set when the database or the keystore failed to open: a backup now would
  /// look fine but hold nothing (the database is an in-memory stand-in).
  final AppFailure? openFailure;

  /// Most bytes the sender has had in flight, to show it never runs ahead.
  var maxBytesInFlight = 0;

  Future<Result<BackupEstimate>> estimate(BackupOptions options) async {
    if (openFailure case final failure?) return Err(failure);
    return switch (await source.read(options)) {
      Ok(:final value) => Ok(estimateOf(value, options)),
      Err(:final failure) => Err(failure),
    };
  }

  BackupJob start(String password, BackupOptions options) {
    final job = _Job(this, password, options);
    job._run();
    return job;
  }

  static Future<void> cleanDir(Directory dir) async {
    try {
      if (!await dir.exists()) return;
      await for (final e in dir.list()) {
        await e.delete(recursive: true).catchError((_) => e);
      }
    } on FileSystemException {
      return;
    }
  }
}

class _Job implements BackupJob {
  _Job(this._writer, this._password, this._options);

  final BackupWriter _writer;
  final String _password;
  final BackupOptions _options;
  final _events = StreamController<BackupEvent>();
  final _inbox = IsolateInbox();
  final _reply = ReceivePort();
  final _exit = ReceivePort();
  final _exited = Completer<void>();
  Isolate? _isolate;
  SendPort? _command;
  var _cancelled = false;
  var _finished = false;
  String? _path;

  @override
  Stream<BackupEvent> get events => _events.stream;

  @override
  Future<void> cancel() async {
    if (_finished || _cancelled) return;
    _cancelled = true;
    _inbox.close();
    _reply.close();
    await _stopWorker();
    await _discardFiles();
    unawaited(_events.close());
  }

  /// Asks the worker to close and delete its file, and waits until it is
  /// gone: while it lives it holds the partial file open, and Windows will not
  /// delete an open file. A worker that does not answer is killed.
  Future<void> _stopWorker() async {
    final isolate = _isolate;
    if (isolate == null) return;
    _command?.send(const BackupAbort());
    const wait = Duration(seconds: 3);
    await _exited.future.timeout(
      wait,
      onTimeout: () => isolate.kill(priority: Isolate.immediate),
    );
    await _exited.future.timeout(wait, onTimeout: () {});
  }

  Future<void> _discardFiles() async {
    final path = _path;
    if (path == null) return;
    for (final f in [File(path), File('$path.part')]) {
      // A just-killed worker can keep its handle for a moment on Windows.
      for (var attempt = 0; attempt < 10; attempt++) {
        try {
          if (await f.exists()) await f.delete();
          break;
        } on FileSystemException {
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
      }
    }
  }

  Future<void> _end(BackupEvent last) async {
    if (_finished || _cancelled) return;
    _finished = true;
    _reply.close();
    await _stopWorker();
    if (last is BackupFailed) await _discardFiles();
    _events.add(last);
    unawaited(_events.close());
  }

  Future<void> _run() async {
    try {
      await _execute();
    } catch (e) {
      await _end(BackupFailed(UnknownFailure(e.toString())));
    }
  }

  Future<void> _execute() async {
    final w = _writer;
    if (w.openFailure case final failure?) return _end(BackupFailed(failure));
    final tooShort = checkBackupPassword(_password);
    if (tooShort != null) return _end(BackupFailed(tooShort));

    final read = await w.source.read(_options);
    if (_cancelled) return;
    if (read is Err<BackupData>) return _end(BackupFailed(read.failure));
    final data = (read as Ok<BackupData>).value;

    final entries = data.tables.length + data.files.length + 1;
    if (entries > w.maxEntries) return _end(_tooLarge);

    final estimate = estimateOf(data, _options);
    final needed = (estimate.bytes * 1.2).ceil() + BackupWriter._spaceMargin;
    try {
      await w.dir.create(recursive: true);
    } on FileSystemException catch (e) {
      return _end(
        BackupFailed(
          isOutOfSpace(e)
              ? const StorageFullFailure('cannot create backup folder')
              : UnknownFailure(e.toString()),
        ),
      );
    }
    final free = await w.storage.freeBytes(w.dir.path);
    if (free != null && free < needed) {
      return _end(const BackupFailed(StorageFullFailure('not enough space')));
    }
    if (_cancelled) return;

    final now = w.clock();
    String two(int n) => n.toString().padLeft(2, '0');
    _path = p.join(
      w.dir.path,
      'SmartWarranty-${now.year}${two(now.month)}${two(now.day)}-'
      '${two(now.hour)}${two(now.minute)}${two(now.second)}-'
      '${now.microsecondsSinceEpoch % 1000000}.swbackup',
    );
    _reply.listen(_inbox.add);
    _exit.listen((_) {
      if (!_exited.isCompleted) _exited.complete();
      _inbox.add(null);
      _exit.close();
    });
    _isolate = await Isolate.spawn(
      backupIsolateMain,
      BackupInit(
        password: _password,
        iterations: w.iterations,
        outputPath: _path!,
        modified: now,
        maxEntries: w.maxEntries,
        replyTo: _reply.sendPort,
        token: nativeKdfToken(),
      ),
      onError: _reply.sendPort,
      onExit: _exit.sendPort,
    );
    if (_cancelled) {
      await _stopWorker();
      await _discardFiles();
      return;
    }
    final port = await _inbox.next();
    if (_cancelled) return;
    if (port is! SendPort) {
      return _end(const BackupFailed(UnknownFailure('backup worker failed')));
    }
    _command = port;

    final total = entries;
    var done = 0;
    var skipped = 0;
    var inFlight = 0;

    Future<bool> send(Object message, {int bytes = 0}) async {
      inFlight += bytes;
      w.maxBytesInFlight = max(w.maxBytesInFlight, inFlight);
      port.send(message);
      final answer = await _inbox.next();
      inFlight -= bytes;
      if (_cancelled) return false;
      if (answer is! BackupAck) {
        await _failFrom(answer);
        return false;
      }
      return true;
    }

    /// True when written, false when the job must stop, null when the source
    /// could not be opened and [skipUnreadable] let it go. A failure after the
    /// first piece cannot be taken back, so it fails the whole backup.
    Future<bool?> entry(
      String name,
      Stream<List<int>> bytes, {
      void Function(List<int>)? onBytes,
      bool skipUnreadable = false,
    }) async {
      final pieces = StreamIterator(bytes);
      try {
        bool more;
        try {
          more = await pieces.moveNext();
        } on Object {
          if (!skipUnreadable) rethrow;
          _events.add(BackupProgress(++done, total));
          return null;
        }
        if (!await send(BackupEntryStart(name))) return false;
        while (more) {
          final piece = pieces.current;
          onBytes?.call(piece);
          for (var i = 0; i < piece.length; i += BackupWriter._pieceSize) {
            final end = min(i + BackupWriter._pieceSize, piece.length);
            final slice = Uint8List.fromList(piece.sublist(i, end));
            if (!await send(BackupChunk(slice), bytes: slice.length)) {
              return false;
            }
          }
          more = await pieces.moveNext();
        }
        if (!await send(const BackupEntryEnd())) return false;
        _events.add(BackupProgress(++done, total));
        return true;
      } finally {
        await pieces.cancel();
      }
    }

    for (final table in data.tables.entries) {
      final text = table.value.isEmpty ? '' : '${table.value.join('\n')}\n';
      if (await entry(
            'data/${table.key}.jsonl',
            Stream.value(utf8.encode(text)),
          ) !=
          true) {
        return;
      }
    }

    final manifestFiles = <Map<String, Object>>[];
    for (final file in data.files) {
      final hash = Sha256().newHashSink();
      var size = 0;
      final ok = await entry(
        'files/${file.id}',
        w.source.openFile(file, _options),
        skipUnreadable: true,
        onBytes: (piece) {
          hash.add(piece);
          size += piece.length;
        },
      );
      if (ok == false) return;
      hash.close();
      if (ok == null) {
        skipped++;
        continue;
      }
      manifestFiles.add({
        'id': file.id,
        'path': 'files/${file.id}',
        'sha256': _hex((await hash.hash()).bytes),
        'size': size,
      });
    }

    final manifest = {
      'format': backupFormat,
      'formatVersion': backupFormatVersion,
      'schemaVersion': data.schemaVersion,
      'appVersion': w.appVersion,
      'createdAt': now.toUtc().toIso8601String(),
      'counts': data.counts,
      'attachmentsIncluded': _options.includeFiles,
      'thumbnailsOnly': _options.includeFiles && _options.thumbnailsOnly,
      'files': manifestFiles,
    };
    final wrote = await entry(
      'manifest.json',
      Stream.value(
        utf8.encode(const JsonEncoder.withIndent('  ').convert(manifest)),
      ),
    );
    if (wrote != true) return;

    port.send(const BackupFinish());
    final result = await _inbox.next();
    if (_cancelled) return;
    if (result is BackupWritten) {
      return _end(
        BackupReady(
          _path!,
          skippedFiles: skipped,
          bytes: await File(_path!).length(),
          skippedFields: data.skippedFields,
        ),
      );
    }
    return _failFrom(result);
  }

  Future<void> _failFrom(Object? message) => _end(
    BackupFailed(switch (message) {
      BackupWriteFailed(tooLarge: true) => _tooLarge.failure,
      BackupWriteFailed(storageFull: true, :final message) =>
        StorageFullFailure(message),
      BackupWriteFailed(:final message) => UnknownFailure(message),
      List(:final first) => UnknownFailure('$first'),
      _ => const UnknownFailure('backup worker stopped'),
    }),
  );

  static const _tooLarge = BackupFailed(
    ValidationFailure('backup too large', [BackupLimitError.tooLarge]),
  );

  static String _hex(List<int> bytes) =>
      bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}
