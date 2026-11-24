import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../crypto/file_cipher.dart';
import '../utils/result.dart';
import 'device_storage.dart';

class StoredFiles {
  const StoredFiles({required this.blobPath, this.thumbPath});

  final String blobPath;
  final String? thumbPath;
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
      await _write(blobPath, id, blob);
      if (thumb != null) await _write(thumbPath!, _thumbId(id), thumb);
      return Ok(StoredFiles(blobPath: blobPath, thumbPath: thumbPath));
    } catch (e) {
      await delete([blobPath, ?thumbPath]);
      return Err(_failure(e));
    }
  }

  Future<Result<StoredFiles>> commit(String id, StoredFiles staged) async {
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

  Future<Result<Uint8List>> readBytes(String cipherId, String path) async {
    try {
      final out = BytesBuilder(copy: false);
      await for (final c in cipher.decrypt(cipherId, _file(path).openRead())) {
        out.add(c);
      }
      return Ok(out.takeBytes());
    } catch (e) {
      return Err(_failure(e));
    }
  }

  /// The decrypted bytes in pieces, for files too large to hold at once.
  Stream<Uint8List> openRead(String cipherId, String path) =>
      cipher.decrypt(cipherId, _file(path).openRead());

  Future<Result<Uint8List>> readThumbnail(String id, String path) =>
      readBytes(_thumbId(id), path);

  Future<Result<File>> readToCache(
    String cipherId,
    String path,
    String extension,
  ) async {
    final target = File(
      p.join(
        cache.path,
        '$cipherId-${DateTime.now().microsecondsSinceEpoch}.$extension',
      ),
    );
    try {
      await cache.create(recursive: true);
      final sink = target.openWrite();
      try {
        await sink.addStream(cipher.decrypt(cipherId, _file(path).openRead()));
      } finally {
        await sink.close();
      }
      return Ok(target);
    } catch (e) {
      await _deleteQuietly(target);
      return Err(_failure(e));
    }
  }

  Future<void> delete(Iterable<String> paths) async {
    for (final path in paths) {
      await _deleteQuietly(_file(path));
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
    if (await cache.exists()) {
      await for (final e in cache.list()) {
        await e.delete(recursive: true).catchError((_) => e);
      }
    }
  }

  File _file(String relative) => File(p.join(root.path, relative));

  Future<void> _move(String from, String to) async {
    final target = _file(to);
    await target.parent.create(recursive: true);
    await _file(from).rename(target.path);
    await storage.syncDirectory(target.parent.path);
  }

  Future<void> _write(String relative, String cipherId, Uint8List plain) async {
    final target = _file(relative);
    final tmp = File('${target.path}.tmp');
    await target.parent.create(recursive: true);
    try {
      final out = await tmp.open(mode: FileMode.write);
      try {
        await for (final chunk in cipher.encrypt(cipherId, plain)) {
          await out.writeFrom(chunk);
        }
        await out.flush();
      } finally {
        await out.close();
      }
      await tmp.rename(target.path);
      await storage.syncDirectory(target.parent.path);
    } catch (_) {
      await _deleteQuietly(tmp);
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
