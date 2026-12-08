import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:path/path.dart' as p;

import '../crypto/file_cipher.dart';
import '../utils/result.dart';
import '../utils/ids.dart';
import 'device_storage.dart';

class StoredFiles {
  const StoredFiles({required this.blobPath, this.thumbPath, this.sha256});

  final String blobPath;
  final String? thumbPath;

  /// Hex SHA-256 of the plain blob, set by [AttachmentStore.put].
  final String? sha256;
}

/// Encrypted attachment files under [root]; paths handed out are relative to it.
class AttachmentStore {
  AttachmentStore({
    required this.root,
    required this.cache,
    required this.cipher,
    required this.storage,
  });

  final Directory root;
  final Directory cache;
  final FileCipher cipher;
  final DeviceStorage storage;

  static const _enospc = 28;
  static const _spaceMargin = 1024 * 1024;

  static String _thumbId(String id) => 'thumb:$id';

  Future<Result<StoredFiles>> put(
    String id,
    Uint8List blob,
    Uint8List? thumb, {
    bool staged = false,
  }) async {
    if (!isUuid(id)) return const Err(ValidationFailure('bad attachment id'));
    final needed =
        ((blob.length + (thumb?.length ?? 0)) * 1.2).ceil() + _spaceMargin;
    final free = await storage.freeBytes(root.path);
    if (free != null && free < needed) {
      return const Err(StorageFullFailure('not enough free space'));
    }
    final blobPath = staged ? 'staging/$id.enc' : 'attachments/$id.enc';
    final thumbPath = thumb == null
        ? null
        : staged
        ? 'staging/$id.thumb.enc'
        : 'thumbs/$id.enc';
    try {
      final sha256 = await _write(blobPath, id, blob, inWorker: true);
      if (thumb != null) {
        await _write(thumbPath!, _thumbId(id), thumb, inWorker: false);
      }
      return Ok(
        StoredFiles(blobPath: blobPath, thumbPath: thumbPath, sha256: sha256),
      );
    } catch (e) {
      await delete([blobPath, ?thumbPath]);
      return Err(_failure(e));
    }
  }

  Future<Result<StoredFiles>> commit(String id, StoredFiles staged) async {
    if (!isUuid(id)) return const Err(ValidationFailure('bad attachment id'));
    final blobPath = 'attachments/$id.enc';
    final thumbPath = staged.thumbPath == null ? null : 'thumbs/$id.enc';
    try {
      await _move(staged.blobPath, blobPath);
      if (thumbPath != null) await _move(staged.thumbPath!, thumbPath);
      return Ok(StoredFiles(blobPath: blobPath, thumbPath: thumbPath));
    } catch (e) {
      await delete([blobPath, ?thumbPath, staged.blobPath, ?staged.thumbPath]);
      return Err(_failure(e));
    }
  }

  /// Decrypts on a worker isolate: a blob may be 25 MB of pure-Dart AES.
  Future<Result<Uint8List>> readBytes(String cipherId, String path) async {
    try {
      final file = _file(path).path;
      final c = await cipher.detached();
      return Ok(await Isolate.run(() => _decryptFile(c, cipherId, file)));
    } catch (e) {
      return Err(_failure(e));
    }
  }

  /// A reader that holds the key bytes and no platform object, for a worker
  /// isolate that reads many files.
  Future<AttachmentReader> detachedReader() async =>
      AttachmentReader._(root.path, await cipher.detached());

  /// Thumbnails are small enough to decrypt without a worker.
  Future<Result<Uint8List>> readThumbnail(String id, String path) async {
    try {
      return Ok(await _decryptFile(cipher, _thumbId(id), _file(path).path));
    } catch (e) {
      return Err(_failure(e));
    }
  }

  Future<Result<File>> readToCache(
    String cipherId,
    String path,
    String extension,
  ) async {
    final target = File(
      p.normalize(
        p.join(
          cache.path,
          '$cipherId-${DateTime.now().microsecondsSinceEpoch}.$extension',
        ),
      ),
    );
    if (!p.isWithin(cache.path, target.path)) {
      return const Err(ValidationFailure('outside cache'));
    }
    final out = target.path;
    try {
      final source = _file(path).path;
      final c = await cipher.detached();
      await cache.create(recursive: true);
      await Isolate.run(() => _decryptToFile(c, cipherId, source, out));
      return Ok(target);
    } catch (e) {
      await _deleteQuietly(target);
      return Err(_failure(e));
    }
  }

  Future<void> delete(Iterable<String> paths) async {
    for (final path in paths) {
      final File f;
      try {
        f = _file(path);
      } on FileSystemException {
        continue;
      }
      await _deleteQuietly(f);
    }
  }

  /// Removes encrypted files no row points to, e.g. after a crash between
  /// the commit rename and the row insert. Files younger than [grace] are kept
  /// because a commit may be in flight.
  Future<int> sweepOrphans(
    Set<String> knownPaths, {
    required DateTime now,
    Duration grace = const Duration(hours: 1),
  }) async {
    var removed = 0;
    for (final dir in ['attachments', 'thumbs']) {
      final d = Directory(p.join(root.path, dir));
      if (!await d.exists()) continue;
      await for (final e in d.list()) {
        if (e is! File || !e.path.endsWith('.enc')) continue;
        final relative = '$dir/${p.basename(e.path)}';
        if (knownPaths.contains(relative)) continue;
        final modified = (await e.stat()).modified;
        if (now.difference(modified) < grace) continue;
        await _deleteQuietly(e);
        removed++;
      }
    }
    return removed;
  }

  Future<void> cleanupOnStart() async {
    if (await root.exists()) {
      await for (final e in root.list(recursive: true)) {
        if (e is File && e.path.endsWith('.tmp')) await _deleteQuietly(e);
      }
    }
    final staging = Directory(p.join(root.path, 'staging'));
    if (await staging.exists()) {
      await staging.delete(recursive: true).catchError((_) => staging);
    }
  }

  File _file(String relative) => _within(root.path, relative);

  Future<void> _move(String from, String to) async {
    final target = _file(to);
    await target.parent.create(recursive: true);
    await _file(from).rename(target.path);
    await storage.syncDirectory(target.parent.path);
  }

  /// Encrypts [plain] into place and returns its hex SHA-256. The rename and
  /// directory sync stay here: they go through a platform channel, which a
  /// worker isolate cannot reach.
  Future<String> _write(
    String relative,
    String cipherId,
    Uint8List plain, {
    required bool inWorker,
  }) async {
    final target = _file(relative);
    final tmp = '${target.path}.tmp';
    await target.parent.create(recursive: true);
    try {
      final String sha256;
      if (inWorker) {
        final c = await cipher.detached();
        sha256 = await Isolate.run(
          () => _encryptToFile(c, cipherId, plain, tmp),
        );
      } else {
        sha256 = await _encryptToFile(cipher, cipherId, plain, tmp);
      }
      await File(tmp).rename(target.path);
      await storage.syncDirectory(target.parent.path);
      return sha256;
    } catch (_) {
      await _deleteQuietly(File(tmp));
      rethrow;
    }
  }

  Future<void> _deleteQuietly(File f) async {
    try {
      if (await f.exists()) await f.delete();
    } on FileSystemException {
      return;
    }
  }

  AppFailure _failure(Object e) => switch (e) {
    FileCipherException() => CryptoFailure(e.message),
    FileSystemException(osError: OSError(errorCode: _enospc)) =>
      const StorageFullFailure('disk full'),
    PathNotFoundException() => NotFoundFailure(e.message),
    _ => UnknownFailure('$e'),
  };
}

/// Decrypts files under an attachment root; made by
/// [AttachmentStore.detachedReader].
class AttachmentReader {
  const AttachmentReader._(this._root, this._cipher);

  final String _root;
  final FileCipher _cipher;

  /// The decrypted blob in pieces, for files too large to hold at once.
  Stream<Uint8List> blob(String id, String path) async* {
    yield* _cipher.decrypt(id, _within(_root, path).openRead());
  }

  Future<Uint8List> thumbnail(String id, String path) async => _decryptFile(
    _cipher,
    AttachmentStore._thumbId(id),
    _within(_root, path).path,
  );
}

File _within(String root, String relative) {
  final path = p.normalize(p.join(root, relative));
  if (!p.isWithin(root, path)) {
    throw FileSystemException('outside the attachment root', relative);
  }
  return File(path);
}

Future<String> _encryptToFile(
  FileCipher cipher,
  String id,
  Uint8List plain,
  String path,
) async {
  final out = await File(path).open(mode: FileMode.write);
  try {
    await for (final chunk in cipher.encrypt(id, plain)) {
      await out.writeFrom(chunk);
    }
    await out.flush();
  } finally {
    await out.close();
  }
  return (await Sha256().hash(plain)).bytes
      .map((b) => b.toRadixString(16).padLeft(2, '0'))
      .join();
}

Future<Uint8List> _decryptFile(
  FileCipher cipher,
  String id,
  String path,
) async {
  final out = BytesBuilder(copy: false);
  await for (final c in cipher.decrypt(id, File(path).openRead())) {
    out.add(c);
  }
  return out.takeBytes();
}

Future<void> _decryptToFile(
  FileCipher cipher,
  String id,
  String source,
  String target,
) async {
  final sink = File(target).openWrite();
  try {
    await sink.addStream(cipher.decrypt(id, File(source).openRead()));
  } finally {
    await sink.close();
  }
}
