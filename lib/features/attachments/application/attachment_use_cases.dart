import 'dart:typed_data';

import 'package:uuid/uuid.dart';

import '../../../core/entitlements/feature_gate.dart';
import '../../../core/files/attachment_processor.dart';
import '../../../core/files/attachment_store.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/result.dart';
import '../../items/domain/item_repository.dart';
import '../domain/attachment.dart';
import '../domain/attachment_repository.dart';
import 'attachment_gate.dart';

typedef AttachmentLimitCheck = Future<AppFailure?> Function(
  String itemId,
  AttachmentKind kind,
);

const _maxFileNameLength = 255;

class StagedAttachment {
  const StagedAttachment({
    required this.id,
    required this.kind,
    required this.source,
    required this.fileName,
    required this.mimeType,
    required this.sizeBytes,
    required this.sha256,
    required this.files,
    this.thumbnail,
  });

  final String id;
  final AttachmentKind kind;
  final AttachmentSource source;
  final String fileName;
  final String mimeType;
  final int sizeBytes;
  final String sha256;
  final StoredFiles files;
  final Uint8List? thumbnail;

  bool get isPdf => mimeType == 'application/pdf';
}

class StageAttachment {
  StageAttachment({required this.store, required this.processor, Uuid? uuid})
    : _uuid = uuid ?? const Uuid();

  final Result<AttachmentStore> store;
  final AttachmentProcessor processor;
  final Uuid _uuid;

  Future<Result<StagedAttachment>> call({
    required Uint8List bytes,
    required String fileName,
    required AttachmentKind kind,
    required AttachmentSource source,
    bool keepBytes = false,
  }) async {
    final s = store;
    if (s is Err<AttachmentStore>) return Err(s.failure);
    final processed = keepBytes
        ? await processor.describe(bytes)
        : await processor.process(bytes);
    if (processed is Err<ProcessedAttachment>) return Err(processed.failure);
    final p = (processed as Ok<ProcessedAttachment>).value;

    final id = _uuid.v4();
    final stored = await (s as Ok<AttachmentStore>).value.put(
      id,
      p.bytes,
      p.thumbnail,
      staged: true,
    );
    if (stored is Err<StoredFiles>) return Err(stored.failure);
    final files = (stored as Ok<StoredFiles>).value;

    return Ok(
      StagedAttachment(
        id: id,
        kind: kind,
        source: source,
        fileName: _cleanName(fileName),
        mimeType: p.mimeType,
        sizeBytes: p.bytes.length,
        sha256: files.sha256!,
        files: files,
        thumbnail: p.thumbnail,
      ),
    );
  }

  String _cleanName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'attachment';
    return trimmed.length > _maxFileNameLength
        ? trimmed.substring(0, _maxFileNameLength)
        : trimmed;
  }
}

/// Moves a staged file into place and inserts its row. Staged files are
/// removed on every failure path.
class CommitStagedAttachment {
  CommitStagedAttachment({
    required this.repo,
    required this.store,
    required this.clock,
    required this.limitCheck,
  });

  final AttachmentRepository repo;
  final Result<AttachmentStore> store;
  final Clock clock;
  final AttachmentLimitCheck limitCheck;

  Future<Result<Attachment>> call(
    String itemId,
    StagedAttachment s, {
    String? serviceEventId,
  }) async {
    final st = store;
    if (st is Err<AttachmentStore>) return Err(st.failure);
    final files = (st as Ok<AttachmentStore>).value;
    final denied = await limitCheck(itemId, s.kind);
    if (denied != null) {
      await files.delete([s.files.blobPath, ?s.files.thumbPath]);
      return Err(denied);
    }
    final moved = await files.commit(s.id, s.files);
    if (moved is Err<StoredFiles>) return Err(moved.failure);
    final finalFiles = (moved as Ok<StoredFiles>).value;
    final inserted = await repo.insert(
      Attachment(
        id: s.id,
        itemId: itemId,
        serviceEventId: serviceEventId,
        kind: s.kind,
        mimeType: s.mimeType,
        fileName: s.fileName,
        blobPath: finalFiles.blobPath,
        thumbPath: finalFiles.thumbPath,
        sizeBytes: s.sizeBytes,
        sha256: s.sha256,
        source: s.source,
        createdAt: clock(),
      ),
    );
    if (inserted is Err<Attachment>) {
      await files.delete([finalFiles.blobPath, ?finalFiles.thumbPath]);
    }
    return inserted;
  }
}

class DiscardStaged {
  DiscardStaged(this._store);

  final Result<AttachmentStore> _store;

  Future<void> call(Iterable<StagedAttachment> staged) async {
    if (_store case Ok(:final value)) {
      await value.delete([
        for (final s in staged) ...[s.files.blobPath, ?s.files.thumbPath],
      ]);
    }
  }
}

class AddAttachment {
  AddAttachment({
    required this.items,
    required this.stage,
    required this.commit,
  });

  final ItemRepository items;
  final StageAttachment stage;
  final CommitStagedAttachment commit;

  Future<Result<Attachment>> call({
    required String itemId,
    required Uint8List bytes,
    required String fileName,
    required AttachmentKind kind,
    required AttachmentSource source,
    String? serviceEventId,
  }) async {
    switch (await items.get(itemId)) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value) when value.deletedAt != null:
        return const Err(NotFoundFailure('item deleted'));
      case Ok():
        break;
    }
    final staged = await stage(
      bytes: bytes,
      fileName: fileName,
      kind: kind,
      source: source,
    );
    if (staged is Err<StagedAttachment>) return Err(staged.failure);
    return commit(
      itemId,
      (staged as Ok<StagedAttachment>).value,
      serviceEventId: serviceEventId,
    );
  }
}

/// Gives an item its own copy of every receipt of another item (#275), so
/// deleting one item never takes the receipt of the other. The stored bytes are
/// kept: encoding the photo again would lose quality with every copy.
class CopyReceipts {
  CopyReceipts({
    required this.repo,
    required this.open,
    required this.stage,
    required this.commit,
  });

  final AttachmentRepository repo;
  final OpenAttachment open;
  final StageAttachment stage;
  final CommitStagedAttachment commit;

  /// Returns how many receipts could not be copied.
  Future<int> call(String fromItemId, String toItemId) async {
    final files = await repo.watchByItem(fromItemId).first;
    var failed = 0;
    for (final a in files) {
      if (a.kind != AttachmentKind.receipt) continue;
      if (await _copy(a, toItemId) is Err) failed++;
    }
    return failed;
  }

  Future<Result<Attachment>> _copy(Attachment a, String toItemId) async {
    final content = await open(a.id);
    if (content is Err<AttachmentContent>) return Err(content.failure);
    final staged = await stage(
      bytes:
          ((content as Ok<AttachmentContent>).value as InMemoryContent).bytes,
      fileName: a.fileName,
      kind: a.kind,
      source: a.source,
      keepBytes: true,
    );
    if (staged is Err<StagedAttachment>) return Err(staged.failure);
    return commit(toItemId, (staged as Ok<StagedAttachment>).value);
  }
}

/// Applies a form's attachment edits once the item itself is saved.
/// Removals go first: the free-plan limit check counts what is in the DB.
class ApplyAttachmentChanges {
  ApplyAttachmentChanges(this._commit, this._delete);

  final CommitStagedAttachment _commit;
  final DeleteAttachment _delete;

  Future<int> call(
    String itemId, {
    required List<StagedAttachment> add,
    required Iterable<String> removeIds,
  }) async {
    var failed = 0;
    for (final id in removeIds) {
      if (await _delete(id) is Err) failed++;
    }
    for (final s in add) {
      if (await _commit(itemId, s) is Err) failed++;
    }
    return failed;
  }
}

class SweepOrphanAttachments {
  SweepOrphanAttachments(this._repo, this._store, this._clock);

  final AttachmentRepository _repo;
  final Result<AttachmentStore> _store;
  final Clock _clock;

  /// Returns how many orphan files were removed.
  Future<int> call() async {
    final store = _store;
    if (store is! Ok<AttachmentStore>) return 0;
    return store.value.sweepOrphans(
      await _repo.knownFilePaths(),
      now: _clock(),
    );
  }
}

class ChangeAttachmentKind {
  ChangeAttachmentKind(this._repo, this._entitlement);

  final AttachmentRepository _repo;
  final Entitlement Function() _entitlement;

  /// The free receipt is exempt from the file limit, so turning it into
  /// anything else makes it count and is checked like adding a file.
  Future<Result<Attachment>> call(String id, AttachmentKind kind) async {
    final current = await _repo.get(id);
    if (current is Err<Attachment>) return current;
    final a = (current as Ok<Attachment>).value;
    if (a.kind == AttachmentKind.receipt && kind != AttachmentKind.receipt) {
      final others = await _repo.watchByItem(a.itemId).first;
      final gate = checkAttach(_entitlement(), [
        for (final o in others)
          if (o.id != id) o.kind,
      ], kind);
      if (gate case Blocked(:final reason)) return Err(BlockedFailure(reason));
    }
    return _repo.changeKind(id, kind);
  }
}

class DeleteAttachment {
  DeleteAttachment(this._repo);

  final AttachmentRepository _repo;

  Future<Result<void>> call(String id) => _repo.softDelete(id);
}

class RestoreAttachment {
  RestoreAttachment(this._repo);

  final AttachmentRepository _repo;

  Future<Result<void>> call(String id) => _repo.restore(id);
}

class WatchAttachments {
  WatchAttachments(this._repo);

  final AttachmentRepository _repo;

  Stream<List<Attachment>> call(String itemId) => _repo.watchByItem(itemId);
}

class WatchProductPhotos {
  WatchProductPhotos(this._repo);

  final AttachmentRepository _repo;

  Stream<Map<String, Attachment>> call() => _repo.watchProductPhotos();
}

sealed class AttachmentContent {
  const AttachmentContent(this.mimeType);
  final String mimeType;
}

class InMemoryContent extends AttachmentContent {
  const InMemoryContent(this.bytes, super.mimeType);
  final Uint8List bytes;
}

class OpenAttachment {
  OpenAttachment(this._repo, this._store);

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
    final r = await store.readBytes(a.id, a.blobPath);
    return switch (r) {
      Ok(:final value) => Ok(InMemoryContent(value, a.mimeType)),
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
