import 'dart:async';

import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/service_history/domain/maintenance_record.dart';
import 'package:smart_warranty/features/service_history/domain/maintenance_repository.dart';

/// Keeps maintenance records in memory, newest first like the database.
class FakeMaintenanceRepository implements MaintenanceRepository {
  FakeMaintenanceRepository([Iterable<MaintenanceRecord> initial = const []])
    : all = [...initial];

  final List<MaintenanceRecord> all;
  final _changes = StreamController<void>.broadcast();
  bool failSaves = false;

  List<MaintenanceRecord> _of(String itemId) => [
    for (final r in all)
      if (r.itemId == itemId) r,
  ]..sort((a, b) => b.date.compareTo(a.date));

  @override
  Stream<List<MaintenanceRecord>> watchByItem(String itemId) {
    late StreamController<List<MaintenanceRecord>> controller;
    StreamSubscription<void>? sub;
    controller = StreamController<List<MaintenanceRecord>>(
      onListen: () {
        controller.add(_of(itemId));
        sub = _changes.stream.listen((_) => controller.add(_of(itemId)));
      },
      onCancel: () {
        sub?.cancel();
      },
    );
    return controller.stream;
  }

  @override
  Future<Result<void>> save(MaintenanceRecord record) async {
    if (failSaves) return const Err(UnknownFailure('database is locked'));
    all[all.indexWhere((r) => r.id == record.id)] = record;
    _changes.add(null);
    return const Ok(null);
  }

  @override
  Future<Result<void>> softDelete(String id) async {
    all.removeWhere((r) => r.id == id);
    _changes.add(null);
    return const Ok(null);
  }
}
