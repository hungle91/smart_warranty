import 'dart:async';

import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/service_history/domain/claim.dart';
import 'package:smart_warranty/features/service_history/domain/claim_repository.dart';

/// Keeps claims in memory and applies the one-open-claim rule like the
/// database does.
class FakeClaimRepository implements ClaimRepository {
  FakeClaimRepository([Iterable<Claim> initial = const []])
    : all = [...initial];

  final List<Claim> all;
  final _changes = StreamController<void>.broadcast();
  DateTime now = DateTime.utc(2026, 12, 24, 9);
  bool failSaves = false;

  List<Claim> _of(String itemId) {
    final claims = [
      for (final c in all)
        if (c.itemId == itemId) c,
    ];
    return [
      ...claims.where((c) => c.isOpen),
      ...claims.where((c) => !c.isOpen),
    ];
  }

  @override
  Stream<List<Claim>> watchByItem(String itemId) {
    late StreamController<List<Claim>> controller;
    StreamSubscription<void>? sub;
    controller = StreamController<List<Claim>>(
      onListen: () {
        controller.add(_of(itemId));
        sub = _changes.stream.listen((_) => controller.add(_of(itemId)));
      },
      // Not returned: that future completes outside a widget test's fake
      // clock and would leave `stream.first` waiting.
      onCancel: () {
        sub?.cancel();
      },
    );
    return controller.stream;
  }

  @override
  Future<Claim?> find(String id) async =>
      all.where((c) => c.id == id).firstOrNull;

  @override
  Future<Result<Claim>> save(Claim claim) async {
    if (failSaves) return const Err(UnknownFailure('database is locked'));
    if (claim.isOpen &&
        all.any(
          (c) => c.itemId == claim.itemId && c.id != claim.id && c.isOpen,
        )) {
      return const Err(
        ValidationFailure('open claim exists', [ClaimError.openClaimExists]),
      );
    }
    final i = all.indexWhere((c) => c.id == claim.id);
    now = now.add(const Duration(seconds: 1));
    final stored = claim.copyWith(
      updatedAt: now,
      rev: i < 0 ? 0 : all[i].rev + 1,
    );
    i < 0 ? all.add(stored) : all[i] = stored;
    _changes.add(null);
    return Ok(stored);
  }

  @override
  Future<Result<void>> softDelete(String id) async {
    all.removeWhere((c) => c.id == id);
    _changes.add(null);
    return const Ok(null);
  }
}
