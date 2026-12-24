import 'package:drift/drift.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../../../core/crypto/crypto_service.dart';
import '../../../core/db/app_database.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/result.dart';
import '../../items/domain/dates.dart';
import '../../items/domain/money.dart';
import '../domain/repair.dart';
import '../domain/repair_repository.dart';
import 'drift_claim_repository.dart';

class DriftRepairRepository implements RepairRepository {
  DriftRepairRepository(this._db, this._crypto, this._clock);

  final AppDatabase _db;
  final Result<CryptoService> _crypto;
  final Clock _clock;

  static const table = DriftClaimRepository.table;
  static const descriptionColumn = DriftClaimRepository.descriptionColumn;
  static const providerColumn = 'provider_enc';

  static const _sqliteFull = 13;
  static const _sqliteForeignKey = 787;

  @override
  Stream<List<Repair>> watchByItem(String itemId) {
    final query = _db.select(_db.serviceEvents)
      ..where(
        (t) =>
            t.itemId.equals(itemId) &
            t.type.equals(repairEventType) &
            t.deletedAt.isNull(),
      )
      ..orderBy([
        (t) => OrderingTerm.desc(t.eventDate),
        (t) => OrderingTerm.desc(t.createdAt),
        (t) => OrderingTerm.asc(t.id),
      ]);
    return query.watch().asyncMap(
      (rows) async => [for (final r in rows) await _toDomain(r)],
    );
  }

  @override
  Future<Repair?> find(String id) async {
    final row = await _row(id);
    return row == null || row.deletedAt != null || row.type != repairEventType
        ? null
        : _toDomain(row);
  }

  @override
  Future<Result<Repair>> save(Repair repair) async {
    final crypto = _crypto;
    if (crypto is! Ok<CryptoService>) {
      return Err((crypto as Err<CryptoService>).failure);
    }
    final now = _clock();
    try {
      return await _db.transaction(() async {
        final existing = await _row(repair.id);
        if (existing != null &&
            (existing.deletedAt != null || existing.type != repairEventType)) {
          return const Err(NotFoundFailure('repair not found'));
        }
        final provider = repair.provider?.trim() ?? '';
        final stored = repair.copyWith(
          description: repair.description.trim(),
          provider: provider.isEmpty ? null : provider,
          createdAt: existing == null
              ? now
              : DateTime.fromMillisecondsSinceEpoch(
                  existing.createdAt,
                  isUtc: true,
                ),
          updatedAt: now,
          rev: existing == null ? 0 : existing.rev + 1,
        );
        final warrantyEnd = stored.warrantyEnd;
        await _db
            .into(_db.serviceEvents)
            .insertOnConflictUpdate(
              ServiceEventsCompanion.insert(
                id: stored.id,
                itemId: stored.itemId,
                type: repairEventType,
                eventDate: toEpochDay(stored.date),
                descriptionEnc: Value(
                  await _enc(
                    crypto.value,
                    stored.description,
                    descriptionColumn,
                    stored.id,
                  ),
                ),
                providerEnc: Value(
                  await _enc(
                    crypto.value,
                    stored.provider,
                    providerColumn,
                    stored.id,
                  ),
                ),
                costMinor: Value(stored.cost?.minor),
                currency: Value(stored.cost?.currency),
                repairWarrantyEnd: Value(
                  warrantyEnd == null ? null : toEpochDay(warrantyEnd),
                ),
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
    if (row == null || row.type != repairEventType) {
      return const Err(NotFoundFailure('repair not found'));
    }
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

  Future<Repair> _toDomain(ServiceEventRow r) async {
    DateTime ms(int v) => DateTime.fromMillisecondsSinceEpoch(v, isUtc: true);
    final cost = r.costMinor;
    final currency = r.currency;
    final warrantyEnd = r.repairWarrantyEnd;
    return Repair(
      id: r.id,
      itemId: r.itemId,
      date: fromEpochDay(r.eventDate),
      description: await _dec(r.descriptionEnc, descriptionColumn, r.id) ?? '',
      provider: await _dec(r.providerEnc, providerColumn, r.id),
      cost: cost == null || currency == null ? null : Money(cost, currency),
      warrantyEnd: warrantyEnd == null ? null : fromEpochDay(warrantyEnd),
      createdAt: ms(r.createdAt),
      updatedAt: ms(r.updatedAt),
      rev: r.rev,
    );
  }
}
