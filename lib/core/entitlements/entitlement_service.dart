import 'dart:async';

import 'package:logging/logging.dart';

import '../utils/clock.dart';
import '../utils/result.dart';
import 'entitlement_cache_store.dart';
import 'feature_gate.dart';
import 'purchases_gateway.dart';

const premiumGrace = Duration(days: 3);

final _log = Logger('EntitlementService');

/// Premium state that survives being offline. The cache is trusted until
/// [premiumGrace] after it expires, and not while the clock reads earlier
/// than the last cache write. A newer answer from the store wins over it;
/// an answer the SDK replays from its own cache does not.
/// Client-only by design (ADR-11).
/// With an empty [apiKey] the SDK is never touched and the user is Free.
class EntitlementService {
  EntitlementService({
    required this._gateway,
    required this._cache,
    required this._clock,
    required this._apiKey,
  });

  final PurchasesGateway _gateway;
  final EntitlementCacheStore _cache;
  final Clock _clock;
  final String _apiKey;
  final _changes = StreamController<Entitlement>.broadcast();
  StreamSubscription<PremiumSnapshot>? _live;
  var _current = Entitlement.free;
  var _connected = false;
  Future<void> _applying = Future.value();

  bool get _enabled => _apiKey.isNotEmpty;

  Entitlement get current => _current;
  Stream<Entitlement> get stream => _changes.stream;

  Future<Entitlement> loadCached() async {
    if (!_enabled) return _current;
    try {
      final cached = await _cache.read();
      _set(cached == null ? Entitlement.free : _fromCache(cached));
    } on Object catch (e) {
      _log.warning('entitlement cache unreadable', e);
    }
    return _current;
  }

  /// When Premium last ran out, or null if it never did (or lasts forever).
  Future<DateTime?> premiumEndedAt() async {
    if (!_enabled) return null;
    try {
      return (await _cache.read())?.expiresAt;
    } on Object catch (e) {
      _log.warning('entitlement cache unreadable', e);
      return null;
    }
  }

  Future<void> init() async {
    if (!_enabled) return;
    await loadCached();
    await _connect();
  }

  /// Re-evaluates the cache when the app returns to the foreground, and
  /// retries a connection that failed earlier. The SDK does not report an
  /// expiry while the app runs, so live data is judged again from the cache.
  Future<void> refresh() async {
    if (!_enabled) return;
    await loadCached();
    if (!_connected) await _connect();
  }

  Future<void> _connect() async {
    try {
      await _gateway.configure(_apiKey);
      _live ??= _gateway.customerInfo.listen(
        _apply,
        onError: (Object e) => _log.warning('customer info failed', e),
      );
      _connected = true;
    } on Object catch (e) {
      _log.warning('purchase SDK unavailable', e);
    }
  }

  Future<Result<Entitlement>> restore() async {
    if (!_enabled) return const Ok(Entitlement.free);
    try {
      await _apply(await _gateway.restore());
      return Ok(_current);
    } on Object catch (e) {
      _log.warning('restore failed', e);
      return Err(UnknownFailure('restore failed: $e'));
    }
  }

  /// Never throws; the paywall maps the outcome to a message.
  Future<PurchaseOutcome> purchase(PremiumPlan plan) async {
    if (!_enabled) return const PurchaseFailed();
    try {
      final outcome = await _gateway.purchase(plan);
      if (outcome is Purchased) await _apply(outcome.snapshot);
      if (outcome is PurchaseAlreadyOwned) return await _claimOwned();
      return outcome;
    } on Object catch (e) {
      _log.warning('purchase failed', e);
      return const PurchaseFailed();
    }
  }

  /// The store already has this purchase on the account, so it is restored
  /// instead of reported as a failure.
  Future<PurchaseOutcome> _claimOwned() async {
    final snapshot = await _gateway.restore();
    await _apply(snapshot);
    return snapshot.isPremium ? Purchased(snapshot) : const PurchaseFailed();
  }

  Future<PremiumSnapshot?> cachedStatus() async {
    try {
      return await _cache.read();
    } on Object {
      return null;
    }
  }

  Future<Result<List<PremiumPackage>>> offerings() async {
    if (!_enabled) return const Ok([]);
    try {
      return Ok(await _gateway.currentOffering());
    } on Object catch (e) {
      _log.warning('offering failed', e);
      return Err(UnknownFailure('offering failed: $e'));
    }
  }

  Future<void> dispose() async {
    await _live?.cancel();
    await _changes.close();
  }

  /// One at a time: each decision reads the cache the previous one wrote.
  Future<void> _apply(PremiumSnapshot snapshot) => _applying = _applying
      .catchError((Object _) {})
      .then((_) => _applyNow(snapshot));

  Future<void> _applyNow(PremiumSnapshot snapshot) async {
    final cached = await cachedStatus();
    if (cached != null && !_isNewer(snapshot, cached)) {
      // Offline, the SDK replays its last answer and judges it by today's
      // clock with a grace that runs from that answer, not from the expiry,
      // so it may say "not premium" before the cache's own grace is over.
      if (_outlasts(snapshot, cached)) await _write(snapshot);
      await loadCached();
      return;
    }
    _set(snapshot.isPremium ? Entitlement.premium : Entitlement.free);
    await _write(snapshot);
  }

  bool _isNewer(PremiumSnapshot snapshot, PremiumSnapshot cached) {
    final incoming = snapshot.requestDate, stored = cached.requestDate;
    return incoming == null || stored == null || incoming.isAfter(stored);
  }

  /// Only a later expiry of a cached Premium; a newer "not premium" stands.
  bool _outlasts(PremiumSnapshot snapshot, PremiumSnapshot cached) {
    final end = snapshot.expiresAt, cachedEnd = cached.expiresAt;
    if (!snapshot.isPremium || !cached.isPremium || cachedEnd == null) {
      return false;
    }
    return end == null || end.isAfter(cachedEnd);
  }

  Future<void> _write(PremiumSnapshot snapshot) async {
    try {
      await _cache.write(snapshot);
    } on Object catch (e) {
      _log.warning('entitlement cache not written', e);
    }
  }

  Entitlement _fromCache(PremiumSnapshot s) {
    final now = _clock();
    final cachedAt = s.cachedAt;
    if (s.isPremium && cachedAt != null && now.isBefore(cachedAt)) {
      _log.warning('clock is before the last cache write, cache ignored');
    }
    return entitlementOfCache(s, now);
  }

  void _set(Entitlement next) {
    if (next == _current) return;
    _current = next;
    if (!_changes.isClosed) _changes.add(next);
  }
}

/// What a cached snapshot is worth at [now]. Code with no
/// [EntitlementService], such as the daily job, reads the cache through this.
Entitlement entitlementOfCache(PremiumSnapshot s, DateTime now) {
  if (!s.isPremium) return Entitlement.free;
  final cachedAt = s.cachedAt;
  // Turning the clock back would otherwise stretch the cache forever.
  if (cachedAt != null && now.isBefore(cachedAt)) return Entitlement.free;
  final end = s.expiresAt;
  return end == null || !now.isAfter(end.add(premiumGrace))
      ? Entitlement.premium
      : Entitlement.free;
}
