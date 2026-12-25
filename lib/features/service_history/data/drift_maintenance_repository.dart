import 'package:drift/drift.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../../../core/crypto/crypto_service.dart';
import '../../../core/db/app_database.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/result.dart';
import '../../items/domain/dates.dart';
import '../../items/domain/money.dart';
import '../../reminders/domain/reminder.dart' show maintenanceReminderId;
import '../domain/maintenance_record.dart';
import '../domain/maintenance_repository.dart';
import 'drift_claim_repository.dart';
import 'drift_repair_repository.dart';

class DriftMaintenanceRepository implements MaintenanceRepository {
  DriftMaintenanceRepository(this._db, this._crypto, this._clock);

  final AppDatabase _db;
  final Result<CryptoService> _crypto;
  final Clock _clock;

  static const _table = DriftClaimRepository.table;
  static const _noteColumn = DriftClaimRepository.descriptionColumn;
  static const _providerColumn = DriftRepairRepository.providerColumn;

  static const _sqliteFull = 13;

  @override
  Stream<List<MaintenanceRecord>> watchByItem(String itemId) {
    final events = _db.serviceEvents;
    final reminders = _db.reminders;
    final query =
        _db.select(events).join([
            leftOuterJoin(
              reminders,
              reminders.id.equalsExp(
                Constant(maintenanceReminderId('')) + events.id,
              ),
            ),
          ])
          ..where(
            events.itemId.equals(itemId) &
                events.type.equals(maintenanceEventType) &
                events.deletedAt.isNull(),
          )
          ..orderBy([
            OrderingTerm.desc(events.eventDate),
            OrderingTerm.desc(events.createdAt),
            OrderingTerm.asc(events.id),
          ]);
    return query.watch().asyncMap(
      (rows) async => [
        for (final r in rows)
          await _toDomain(
            r.readTable(events),
            r.readTableOrNull(reminders)?.title ?? '',
          ),
      ],
    );
  }

  @override
  Future<Result<void>> save(MaintenanceRecord record) async {
    final crypto = _crypto;
    if (crypto is! Ok<CryptoService>) {
      return Err((crypto as Err<CryptoService>).failure);
    }
    Future<Uint8List?> enc(String? text, String column) async {
      final plain = text?.trim() ?? '';
      return plain.isEmpty
          ? null
          : crypto.value.encryptField(plain, _table, column, record.id);
    }

    try {
      return await _db.transaction(() async {
        final row = await _live(record.id);
        if (row == null) {
          return const Err(NotFoundFailure('maintenance record not found'));
        }
        await _write(
          row,
          ServiceEventsCompanion(
            eventDate: Value(toEpochDay(record.date)),
            descriptionEnc: Value(await enc(record.note, _noteColumn)),
            providerEnc: Value(await enc(record.provider, _providerColumn)),
            costMinor: Value(record.cost?.minor),
            currency: Value(record.cost?.currency),
          ),
        );
        return const Ok(null);
      });
    } on SqliteException catch (e) {
      return Err(
        e.resultCode == _sqliteFull
            ? StorageFullFailure(e.message)
            : UnknownFailure(e.message),
      );
    }
  }

  @override
  Future<Result<void>> softDelete(String id) async {
    final row = await _live(id);
    if (row == null) {
      return const Err(NotFoundFailure('maintenance record not found'));
    }
    await _write(
      row,
      ServiceEventsCompanion(deletedAt: Value(_clock().millisecondsSinceEpoch)),
    );
    return const Ok(null);
  }

  Future<ServiceEventRow?> _live(String id) =>
      (_db.select(_db.serviceEvents)..where(
            (t) =>
                t.id.equals(id) &
                t.type.equals(maintenanceEventType) &
                t.deletedAt.isNull(),
          ))
          .getSingleOrNull();

  Future<void> _write(ServiceEventRow row, ServiceEventsCompanion change) =>
      (_db.update(_db.serviceEvents)..where((t) => t.id.equals(row.id))).write(
        change.copyWith(
          updatedAt: Value(_clock().millisecondsSinceEpoch),
          rev: Value(row.rev + 1),
        ),
      );

  /// A field that cannot be decrypted reads as empty.
  Future<String?> _dec(Uint8List? blob, String column, String id) async {
    final crypto = _crypto;
    if (blob == null || crypto is! Ok<CryptoService>) return null;
    final plain = await crypto.value.decryptField(blob, _table, column, id);
    return plain is Ok<String> ? plain.value : null;
  }

  Future<MaintenanceRecord> _toDomain(ServiceEventRow r, String title) async {
    DateTime ms(int v) => DateTime.fromMillisecondsSinceEpoch(v, isUtc: true);
    final cost = r.costMinor;
    final currency = r.currency;
    return MaintenanceRecord(
      id: r.id,
      itemId: r.itemId,
      title: title,
      date: fromEpochDay(r.eventDate),
      note: await _dec(r.descriptionEnc, _noteColumn, r.id),
      provider: await _dec(r.providerEnc, _providerColumn, r.id),
      cost: cost == null || currency == null ? null : Money(cost, currency),
      createdAt: ms(r.createdAt),
      updatedAt: ms(r.updatedAt),
      rev: r.rev,
    );
  }
}
