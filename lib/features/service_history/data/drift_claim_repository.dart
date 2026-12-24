import 'package:drift/drift.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../../../core/crypto/crypto_service.dart';
import '../../../core/db/app_database.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/result.dart';
import '../../items/domain/dates.dart';
import '../domain/claim.dart';
import '../domain/claim_repository.dart';

class DriftClaimRepository implements ClaimRepository {
  DriftClaimRepository(this._db, this._crypto, this._clock);

  final AppDatabase _db;
  final Result<CryptoService> _crypto;
  final Clock _clock;

  static const table = 'service_events';
  static const descriptionColumn = 'description_enc';
  static const referenceColumn = 'reference_enc';

  static const _sqliteFull = 13;
  static const _sqliteForeignKey = 787;

  @override
  Stream<List<Claim>> watchByItem(String itemId) {
    final query = _db.select(_db.serviceEvents)
      ..where(
        (t) =>
            t.itemId.equals(itemId) &
            t.type.equals(claimEventType) &
            t.deletedAt.isNull(),
      )
      ..orderBy([
        (t) => OrderingTerm.desc(t.createdAt),
        (t) => OrderingTerm.asc(t.id),
      ]);
    return query.watch().asyncMap((rows) async {
      final claims = [for (final r in rows) ?await _toDomain(r)];
      return [
        ...claims.where((c) => c.isOpen),
        ...claims.where((c) => !c.isOpen),
      ];
    });
  }

  @override
  Future<Claim?> find(String id) async {
    final row = await _row(id);
    return row == null || row.deletedAt != null || row.type != claimEventType
        ? null
        : _toDomain(row);
  }

  @override
  Future<Result<Claim>> save(Claim claim) async {
    final crypto = _crypto;
    if (crypto is! Ok<CryptoService>) {
      return Err((crypto as Err<CryptoService>).failure);
    }
    final now = _clock();
    try {
      return await _db.transaction(() async {
        final existing = await _row(claim.id);
        if (existing?.deletedAt != null) {
          return const Err(NotFoundFailure('claim deleted'));
        }
        if (claim.isOpen && await _hasOtherOpen(claim)) {
          return const Err(
            ValidationFailure('open claim exists', [
              ClaimError.openClaimExists,
            ]),
          );
        }
        final stored = claim.copyWith(
          createdAt: existing == null
              ? now
              : DateTime.fromMillisecondsSinceEpoch(
                  existing.createdAt,
                  isUtc: true,
                ),
          updatedAt: now,
          rev: existing == null ? 0 : existing.rev + 1,
        );
        await _db
            .into(_db.serviceEvents)
            .insertOnConflictUpdate(
              ServiceEventsCompanion.insert(
                id: stored.id,
                itemId: stored.itemId,
                type: claimEventType,
                eventDate: toEpochDay(stored.date),
                status: Value(stored.status.code),
                descriptionEnc: Value(
                  await _enc(
                    crypto.value,
                    stored.description,
                    descriptionColumn,
                    stored.id,
                  ),
                ),
                referenceEnc: Value(
                  await _enc(
                    crypto.value,
                    stored.reference,
                    referenceColumn,
                    stored.id,
                  ),
                ),
                followUpReminderId: Value(stored.followUpReminderId),
                createdAt: stored.createdAt.millisecondsSinceEpoch,
                updatedAt: stored.updatedAt.millisecondsSinceEpoch,
                rev: Value(stored.rev),
              ),
            );
        return Ok(stored);
      });
    } on SqliteException catch (e) {
      return Err(
        e.resultCode == _sqliteFull
            ? StorageFullFailure(e.message)
            : e.extendedResultCode == _sqliteForeignKey
            ? NotFoundFailure(e.message)
            : UnknownFailure(e.message),
      );
    }
  }

  @override
  Future<Result<void>> softDelete(String id) async {
    final row = await _row(id);
    if (row == null) return const Err(NotFoundFailure('claim not found'));
    if (row.deletedAt != null) return const Ok(null);
    final now = _clock().millisecondsSinceEpoch;
    await (_db.update(_db.serviceEvents)..where((t) => t.id.equals(id))).write(
      ServiceEventsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        rev: Value(row.rev + 1),
      ),
    );
    return const Ok(null);
  }

  Future<bool> _hasOtherOpen(Claim claim) async {
    final t = _db.serviceEvents;
    final others =
        await (_db.selectOnly(t)
              ..addColumns([t.id])
              ..where(
                t.itemId.equals(claim.itemId) &
                    t.type.equals(claimEventType) &
                    t.deletedAt.isNull() &
                    t.id.equals(claim.id).not() &
                    t.status.isIn([
                      for (final s in ClaimStatus.values)
                        if (s.isOpen) s.code,
                    ]),
              )
              ..limit(1))
            .get();
    return others.isNotEmpty;
  }

  Future<ServiceEventRow?> _row(String id) => (_db.select(
    _db.serviceEvents,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<Uint8List?> _enc(
    CryptoService crypto,
    String? plain,
    String column,
    String id,
  ) async => plain == null || plain.isEmpty
      ? null
      : crypto.encryptField(plain, table, column, id);

  /// A field that cannot be decrypted reads as empty.
  Future<String?> _dec(Uint8List? blob, String column, String id) async {
    final crypto = _crypto;
    if (blob == null || crypto is! Ok<CryptoService>) return null;
    final plain = await crypto.value.decryptField(blob, table, column, id);
    return plain is Ok<String> ? plain.value : null;
  }

  /// Null for a status this version does not know.
  Future<Claim?> _toDomain(ServiceEventRow r) async {
    final status = ClaimStatus.fromCode(r.status);
    if (status == null) return null;
    DateTime ms(int v) => DateTime.fromMillisecondsSinceEpoch(v, isUtc: true);
    return Claim(
      id: r.id,
      itemId: r.itemId,
      date: fromEpochDay(r.eventDate),
      status: status,
      description: await _dec(r.descriptionEnc, descriptionColumn, r.id) ?? '',
      reference: await _dec(r.referenceEnc, referenceColumn, r.id),
      followUpReminderId: r.followUpReminderId,
      createdAt: ms(r.createdAt),
      updatedAt: ms(r.updatedAt),
      rev: r.rev,
    );
  }
}
