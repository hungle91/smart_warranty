import 'package:drift/drift.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../../../core/db/app_database.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/result.dart';
import '../domain/attachment.dart';
import '../domain/attachment_repository.dart';

class DriftAttachmentRepository implements AttachmentRepository {
  DriftAttachmentRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  static const _sqliteFull = 13;
  static const _sqliteForeignKey = 787;

  @override
  Future<Result<Attachment>> insert(Attachment a) async {
    try {
      await _db
          .into(_db.attachments)
          .insert(
            AttachmentsCompanion.insert(
              id: a.id,
              itemId: a.itemId,
              serviceEventId: Value(a.serviceEventId),
              kind: a.kind.code,
              mimeType: a.mimeType,
              fileName: a.fileName,
              blobPath: a.blobPath,
              thumbPath: Value(a.thumbPath),
              sizeBytes: a.sizeBytes,
              sha256: a.sha256,
              source: a.source.code,
              createdAt: a.createdAt.millisecondsSinceEpoch,
            ),
          );
    } on SqliteException catch (e) {
      return Err(
        e.resultCode == _sqliteFull
            ? StorageFullFailure(e.message)
            : e.extendedResultCode == _sqliteForeignKey
            ? NotFoundFailure(e.message)
            : UnknownFailure(e.message),
      );
    }
    return get(a.id);
  }

  @override
  Future<Result<Attachment>> get(String id) async {
    final row = await _row(id);
    return row == null
        ? const Err(NotFoundFailure('attachment not found'))
        : Ok(_toDomain(row));
  }

  @override
  Stream<List<Attachment>> watchByItem(String itemId) =>
      _watch((t) => t.itemId.equals(itemId) & t.serviceEventId.isNull());

  @override
  Stream<List<Attachment>> watchByEvent(String serviceEventId) =>
      _watch((t) => t.serviceEventId.equals(serviceEventId));

  Stream<List<Attachment>> _watch(
    Expression<bool> Function($AttachmentsTable t) owner,
  ) {
    final query = _db.select(_db.attachments)
      ..where((t) => owner(t) & t.deletedAt.isNull())
      ..orderBy([
        (t) => OrderingTerm.asc(t.createdAt),
        (t) => OrderingTerm.asc(t.id),
      ]);
    return query.watch().map((rows) => [for (final r in rows) _toDomain(r)]);
  }

  @override
  Stream<Map<String, Attachment>> watchProductPhotos() {
    final query = _db.select(_db.attachments)
      ..where(
        (t) =>
            t.kind.equals(AttachmentKind.photo.code) &
            t.serviceEventId.isNull() &
            t.mimeType.equals('application/pdf').not() &
            t.deletedAt.isNull(),
      )
      ..orderBy([
        (t) => OrderingTerm.asc(t.createdAt),
        (t) => OrderingTerm.asc(t.id),
      ]);
    return query.watch().map((rows) {
      final photos = <String, Attachment>{};
      for (final r in rows) {
        photos.putIfAbsent(r.itemId, () => _toDomain(r));
      }
      return photos;
    });
  }

  @override
  Future<Result<Attachment>> changeKind(String id, AttachmentKind kind) async {
    final row = await _row(id);
    if (row == null || row.deletedAt != null) {
      return const Err(NotFoundFailure('attachment not found'));
    }
    await (_db.update(_db.attachments)..where((t) => t.id.equals(id))).write(
      AttachmentsCompanion(kind: Value(kind.code), rev: Value(row.rev + 1)),
    );
    return get(id);
  }

  @override
  Future<Result<void>> softDelete(String id) async {
    final row = await _row(id);
    if (row == null) return const Err(NotFoundFailure('attachment not found'));
    if (row.deletedAt != null) return const Ok(null);
    await (_db.update(_db.attachments)..where((t) => t.id.equals(id))).write(
      AttachmentsCompanion(
        deletedAt: Value(_clock().millisecondsSinceEpoch),
        rev: Value(row.rev + 1),
      ),
    );
    return const Ok(null);
  }

  @override
  Future<Result<void>> restore(String id) async {
    final row = await _row(id);
    if (row == null) return const Err(NotFoundFailure('attachment not found'));
    if (row.deletedAt == null) return const Ok(null);
    await (_db.update(_db.attachments)..where((t) => t.id.equals(id))).write(
      AttachmentsCompanion(
        deletedAt: const Value(null),
        rev: Value(row.rev + 1),
      ),
    );
    return const Ok(null);
  }

  @override
  Future<Set<String>> knownFilePaths() async {
    final rows = await _db.select(_db.attachments).get();
    return {
      for (final r in rows) ...[r.blobPath, ?r.thumbPath],
    };
  }

  Future<AttachmentRow?> _row(String id) => (_db.select(
    _db.attachments,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Attachment _toDomain(AttachmentRow r) => Attachment(
    id: r.id,
    itemId: r.itemId,
    serviceEventId: r.serviceEventId,
    kind: AttachmentKind.fromCode(r.kind),
    mimeType: r.mimeType,
    fileName: r.fileName,
    blobPath: r.blobPath,
    thumbPath: r.thumbPath,
    sizeBytes: r.sizeBytes,
    sha256: r.sha256,
    source: AttachmentSource.fromCode(r.source),
    createdAt: DateTime.fromMillisecondsSinceEpoch(r.createdAt, isUtc: true),
    deletedAt: r.deletedAt == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(r.deletedAt!, isUtc: true),
    rev: r.rev,
  );
}
