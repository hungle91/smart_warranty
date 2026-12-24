import 'dart:async';

import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/reminders/domain/reminder_sync.dart';
import 'package:smart_warranty/features/service_history/domain/repair.dart';
import 'package:smart_warranty/features/service_history/domain/repair_repository.dart';

/// Keeps repairs in memory, newest first like the database.
class FakeRepairRepository implements RepairRepository {
  FakeRepairRepository([Iterable<Repair> initial = const []])
    : all = [...initial];

  final List<Repair> all;
  final _changes = StreamController<void>.broadcast();
  bool failSaves = false;

  List<Repair> _of(String itemId) => [
    for (final r in all)
      if (r.itemId == itemId) r,
  ]..sort((a, b) => b.date.compareTo(a.date));

  @override
  Stream<List<Repair>> watchByItem(String itemId) {
    late StreamController<List<Repair>> controller;
    StreamSubscription<void>? sub;
    controller = StreamController<List<Repair>>(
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
  Future<Repair?> find(String id) async =>
      all.where((r) => r.id == id).firstOrNull;

  @override
  Future<Result<Repair>> save(Repair repair) async {
    if (failSaves) return const Err(UnknownFailure('database is locked'));
    final i = all.indexWhere((r) => r.id == repair.id);
    final provider = repair.provider?.trim() ?? '';
    final stored = repair.copyWith(
      description: repair.description.trim(),
      provider: provider.isEmpty ? null : provider,
      rev: i < 0 ? 0 : all[i].rev + 1,
    );
    i < 0 ? all.add(stored) : all[i] = stored;
    _changes.add(null);
    return Ok(stored);
  }

  @override
  Future<Result<void>> softDelete(String id) async {
    all.removeWhere((r) => r.id == id);
    _changes.add(null);
    return const Ok(null);
  }
}

class FakeReminderSync implements ReminderSync {
  final synced = <String>[];
  var notified = 0;
  var failing = false;

  @override
  Future<void> syncItem(String itemId) async {
    if (failing) throw StateError('database is locked');
    synced.add(itemId);
  }

  @override
  Future<void> syncAll() async {}

  @override
  Future<void> notifyChanged() async => notified++;
}
