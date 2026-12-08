import 'package:drift/drift.dart';

import '../db/app_database.dart';
import '../utils/clock.dart';
import 'purchases_gateway.dart';

/// The table holds one row; the schema rejects any other id.
const _singletonId = 1;

class EntitlementCacheStore {
  EntitlementCacheStore(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  Future<PremiumSnapshot?> read() async {
    final row = await (_db.select(
      _db.entitlementCache,
    )..where((t) => t.id.equals(_singletonId))).getSingleOrNull();
    if (row == null) return null;
    return PremiumSnapshot(
      isPremium: row.isPremium,
      productId: row.productId,
      expiresAt: _utc(row.expiresAt),
      willRenew: row.willRenew,
      cachedAt: DateTime.fromMillisecondsSinceEpoch(row.updatedAt, isUtc: true),
      requestDate: _utc(row.requestDate),
    );
  }

  /// A "not premium" snapshot carries no expiry, so the last one stays: it is
  /// when Premium ended, which the 30-day backup grace counts from.
  /// The request date only moves forward.
  Future<void> write(PremiumSnapshot snapshot) async {
    final previous = await read();
    final expiresAt = snapshot.isPremium || snapshot.expiresAt != null
        ? snapshot.expiresAt
        : previous?.expiresAt;
    final requestDate = _later(snapshot.requestDate, previous?.requestDate);
    await _db
        .into(_db.entitlementCache)
        .insertOnConflictUpdate(
          EntitlementCacheCompanion.insert(
            id: const Value(_singletonId),
            isPremium: snapshot.isPremium,
            productId: Value(snapshot.productId),
            expiresAt: Value(expiresAt?.millisecondsSinceEpoch),
            willRenew: Value(snapshot.willRenew),
            updatedAt: _clock().millisecondsSinceEpoch,
            requestDate: Value(requestDate?.millisecondsSinceEpoch),
          ),
        );
  }

  static DateTime? _utc(int? ms) =>
      ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);

  static DateTime? _later(DateTime? a, DateTime? b) =>
      a == null || (b != null && b.isAfter(a)) ? b : a;
}
