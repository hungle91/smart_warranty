import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/utils/clock.dart';
import '../../items/domain/dates.dart';
import '../data/reminder_rows.dart';
import '../domain/reminder_planner.dart';
import '../domain/reminder_settings.dart';

/// Brings the stored `WARRANTY_AUTO` reminders in line with what
/// [planWarrantyReminders] wants. Safe to run any number of times.
class ReminderSync {
  ReminderSync(this._db, this._clock, {this.onSynced});

  final AppDatabase _db;
  final Clock _clock;

  /// Hook for the notification scheduler (S3.2), run after every committed
  /// sync.
  Future<void> Function()? onSynced;

  /// Runs inside the caller's transaction when there is one. Callers that
  /// write items call [notifyChanged] once that transaction has committed.
  Future<void> syncItem(String itemId) => _db.transaction(() async {
    await _sync(itemId, await _settings());
  });

  Future<void> syncAll() async {
    await _db.transaction(() async {
      final settings = await _settings();
      final ids = await (_db.selectOnly(
        _db.items,
      )..addColumns([_db.items.id])).map((r) => r.read(_db.items.id)!).get();
      for (final id in ids) {
        await _sync(id, settings);
      }
    });
    await notifyChanged();
  }

  Future<void> notifyChanged() async => onSynced?.call();

  Future<ReminderSettings> _settings() async =>
      ReminderSettings.fromMap(await _db.readSettings());

  Future<void> _sync(String itemId, ReminderSettings settings) async {
    final item = await (_db.select(
      _db.items,
    )..where((t) => t.id.equals(itemId))).getSingleOrNull();
    final existing =
        await (_db.select(_db.reminders)..where(
              (t) => t.itemId.equals(itemId) & t.type.equals('WARRANTY_AUTO'),
            ))
            .get();
    final now = _clock();
    final plan = planWarrantyReminders(
      itemId: itemId,
      warrantyEnd: item?.warrantyEnd,
      offsets: _offsetsOf(item?.reminderOffsetsOverride) ?? settings.offsets,
      enabled:
          item != null &&
          item.deletedAt == null &&
          item.remindersEnabled &&
          settings.enabled,
      timeOfDay: settings.timeOfDay,
      today: toEpochDay(now),
      now: now.toUtc(),
      existing: [for (final r in existing) ?reminderFromRow(r)],
    );
    if (plan.deleteIds.isNotEmpty) {
      await (_db.delete(
        _db.reminders,
      )..where((t) => t.id.isIn(plan.deleteIds))).go();
    }
    for (final r in plan.upserts) {
      await _db
          .into(_db.reminders)
          .insertOnConflictUpdate(reminderToCompanion(r));
    }
  }

  List<int>? _offsetsOf(String? json) {
    if (json == null) return null;
    try {
      return (jsonDecode(json) as List).cast<int>().toList();
    } on Object {
      return null;
    }
  }
}
