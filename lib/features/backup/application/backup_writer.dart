import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart' as p;

import '../../../core/crypto/backup_cipher.dart';
import '../../../core/crypto/backup_key.dart';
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

  Future<Result<BackupEstimate>> estimate(BackupOptions options) async {
    if (openFailure case final failure?) return Err(failure);
    return switch (await source.read(options)) {
      Ok(:final value) => Ok(estimateOf(value, options)),
      Err(:final failure) => Err(failure),
    };
  }

  BackupJob start(String password, BackupOptions options) {
    final job = _Job(this, options, password: password);
    job._run();
    return job;
  }

  /// A backup under a key made earlier from the password, for when nobody is
  /// there to type it. The password that made [key] opens the file.
  BackupJob startWithKey(BackupKey key, BackupOptions options) {
    final job = _Job(this, options, key: key);
    job._run();
    return job;
  }
}

class _Job implements BackupJob {
  _Job(this._writer, this._options, {this._password, this._key});

  final BackupWriter _writer;
  final String? _password;
  final BackupKey? _key;
  final BackupOptions _options;
  final _events = StreamController<BackupEvent>();
  final _inbox = IsolateInbox();
  final _reply = ReceivePort();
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
    final password = _password;
    final tooShort = password == null ? null : checkBackupPassword(password);
    if (tooShort != null) return _end(BackupFailed(tooShort));

    final read = await w.source.read(_options);
    if (_cancelled) return;
    if (read is Err<BackupData>) return _end(BackupFailed(read.failure));
    final data = (read as Ok<BackupData>).value;

    if (data.entryCount > w.maxEntries) return _end(_tooLarge);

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
    // Asked for only when there are files: it carries the attachment key.
    final reader = data.files.isEmpty ? null : await w.source.fileReader();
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
    // Made here, not with the job: a job that fails before this point would
    // leave the port open.
    final exit = ReceivePort();
    exit.listen((_) {
      if (!_exited.isCompleted) _exited.complete();
      _inbox.add(null);
      exit.close();
    });
    try {
      _isolate = await Isolate.spawn(
        backupIsolateMain,
        BackupInit(
          password: _password,
          key: _key,
          iterations: w.iterations,
          outputPath: _path!,
          createdAt: now,
          maxEntries: w.maxEntries,
          replyTo: _reply.sendPort,
          data: data,
          reader: reader,
          appVersion: w.appVersion,
          attachmentsIncluded: _options.includeFiles,
          token: nativeKdfToken(),
        ),
        onError: _reply.sendPort,
        onExit: exit.sendPort,
      );
    } catch (_) {
      exit.close();
      rethrow;
    }
    if (_cancelled) {
      await _stopWorker();
      await _discardFiles();
      return;
    }
    while (true) {
      final message = await _inbox.next();
      if (_cancelled) return;
      switch (message) {
        case SendPort():
          _command = message;
        case BackupProgress():
          _events.add(message);
        case BackupWritten(:final skippedFiles):
          return _end(
            BackupReady(
              _path!,
              skippedFiles: skippedFiles,
              bytes: await File(_path!).length(),
              skippedFields: data.skippedFields,
            ),
          );
        default:
          return _failFrom(message);
      }
    }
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
}
