import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:uuid/uuid.dart';

import '../../../core/files/attachment_processor.dart';
import '../../../core/files/attachment_store.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/result.dart';
import '../../items/domain/item_repository.dart';
import '../domain/attachment.dart';
import '../domain/attachment_repository.dart';

typedef AttachmentLimitCheck = Future<AppFailure?> Function(String itemId);

Future<AppFailure?> allowAnyAttachmentCount(String itemId) async => null;

const _maxFileNameLength = 255;

class AddAttachment {
  AddAttachment({
    required this.repo,
    required this.items,
    required this.store,
    required this.processor,
    required this.clock,
    required this.limitCheck,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  final AttachmentRepository repo;
  final ItemRepository items;
  final Result<AttachmentStore> store;
  final AttachmentProcessor processor;
  final Clock clock;
  final AttachmentLimitCheck limitCheck;
  final Uuid _uuid;

  Future<Result<Attachment>> call({
    required String itemId,
    required Uint8List bytes,
    required String fileName,
    required AttachmentKind kind,
    required AttachmentSource source,
  }) async {
    final s = store;
    if (s is Err<AttachmentStore>) return Err(s.failure);
    final denied = await limitCheck(itemId);
    if (denied != null) return Err(denied);
    final item = await items.get(itemId);
    switch (item) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value) when value.deletedAt != null:
        return const Err(NotFoundFailure('item deleted'));
      case Ok():
        break;
    }

    final processed = await processor.process(bytes);
    if (processed is Err<ProcessedAttachment>) return Err(processed.failure);
    final p = (processed as Ok<ProcessedAttachment>).value;

    final id = _uuid.v4();
    final stored = await (s as Ok<AttachmentStore>).value.put(
      id,
      p.bytes,
      p.thumbnail,
    );
    if (stored is Err<StoredFiles>) return Err(stored.failure);
    final files = (stored as Ok<StoredFiles>).value;

    final hash = await Sha256().hash(p.bytes);
    final inserted = await repo.insert(
      Attachment(
        id: id,
        itemId: itemId,
        kind: kind,
        mimeType: p.mimeType,
        fileName: _cleanName(fileName),
        blobPath: files.blobPath,
        thumbPath: files.thumbPath,
        sizeBytes: p.bytes.length,
        sha256: hash.bytes
            .map((b) => b.toRadixString(16).padLeft(2, '0'))
            .join(),
        source: source,
        createdAt: clock(),
      ),
    );
    if (inserted is Err<Attachment>) {
      await s.value.delete([files.blobPath, ?files.thumbPath]);
    }
    return inserted;
  }

  String _cleanName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'attachment';
    return trimmed.length > _maxFileNameLength
        ? trimmed.substring(0, _maxFileNameLength)
        : trimmed;
  }
}

class ChangeAttachmentKind {
  ChangeAttachmentKind(this._repo);

  final AttachmentRepository _repo;

  Future<Result<Attachment>> call(String id, AttachmentKind kind) =>
      _repo.changeKind(id, kind);
}

class DeleteAttachment {
  DeleteAttachment(this._repo);

  final AttachmentRepository _repo;

  Future<Result<void>> call(String id) => _repo.softDelete(id);
}

class WatchAttachments {
  WatchAttachments(this._repo);

  final AttachmentRepository _repo;

  Stream<List<Attachment>> call(String itemId) => _repo.watchByItem(itemId);
}

sealed class AttachmentContent {
  const AttachmentContent(this.mimeType);
  final String mimeType;

  /// Call when the viewer is closed; removes any decrypted copy on disk.
  Future<void> release() async {}
}

class InMemoryContent extends AttachmentContent {
  const InMemoryContent(this.bytes, super.mimeType);
  final Uint8List bytes;
}

class CachedFileContent extends AttachmentContent {
  const CachedFileContent(this.file, super.mimeType);
  final File file;

  @override
  Future<void> release() async {
    try {
      if (await file.exists()) await file.delete();
    } on FileSystemException {
      return;
    }
  }
}

class OpenAttachment {
  OpenAttachment(this._repo, this._store);

  static const inMemoryLimit = 10 * 1024 * 1024;

  final AttachmentRepository _repo;
  final Result<AttachmentStore> _store;

  Future<Result<AttachmentContent>> call(String id) async {
    final s = _store;
    if (s is Err<AttachmentStore>) return Err(s.failure);
    final store = (s as Ok<AttachmentStore>).value;
    final found = await _repo.get(id);
    if (found is Err<Attachment>) return Err(found.failure);
    final a = (found as Ok<Attachment>).value;
    if (a.deletedAt != null) {
      return const Err(NotFoundFailure('attachment deleted'));
    }
    if (a.sizeBytes < inMemoryLimit) {
      final r = await store.readBytes(a.id, a.blobPath);
      return switch (r) {
        Ok(:final value) => Ok(InMemoryContent(value, a.mimeType)),
        Err(:final failure) => Err(failure),
      };
    }
    final r = await store.readToCache(
      a.id,
      a.blobPath,
      a.isPdf ? 'pdf' : 'jpg',
    );
    return switch (r) {
      Ok(:final value) => Ok(CachedFileContent(value, a.mimeType)),
      Err(:final failure) => Err(failure),
    };
  }
}

class OpenThumbnail {
  OpenThumbnail(this._repo, this._store);

  final AttachmentRepository _repo;
  final Result<AttachmentStore> _store;

  /// Ok(null) when the attachment has no thumbnail (e.g. an unrenderable PDF).
  Future<Result<Uint8List?>> call(String id) async {
    final s = _store;
    if (s is Err<AttachmentStore>) return Err(s.failure);
    final found = await _repo.get(id);
    if (found is Err<Attachment>) return Err(found.failure);
    final a = (found as Ok<Attachment>).value;
    if (a.deletedAt != null) {
      return const Err(NotFoundFailure('attachment deleted'));
    }
    final path = a.thumbPath;
    if (path == null) return const Ok(null);
    return switch (await (s as Ok<AttachmentStore>).value.readThumbnail(
      a.id,
      path,
    )) {
      Ok(:final value) => Ok(value),
      Err(:final failure) => Err(failure),
    };
  }
}
