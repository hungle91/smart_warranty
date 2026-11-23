import 'dart:convert';

import '../../../core/db/app_database.dart';
import '../../../core/utils/clock.dart';
import '../../items/domain/dates.dart';
import '../domain/reminder_planner.dart';
import '../domain/reminder_settings.dart';
import '../domain/reminder_sync.dart';
import 'reminder_rows.dart';

/// Brings the stored `WARRANTY_AUTO` reminders in line with what
/// [planWarrantyReminders] wants. Safe to run any number of times.
class DriftReminderSync implements ReminderSync {
  DriftReminderSync(this._db, this._clock, {this.onSynced});

  final AppDatabase _db;
  final Clock _clock;

  /// Hook for the notification scheduler (S3.2), run after every committed
  /// sync.
  Future<void> Function()? onSynced;

  @override
  Future<void> syncItem(String itemId) => _db.transaction(() async {
    final item = await (_db.select(
      _db.items,
    )..where((t) => t.id.equals(itemId))).getSingleOrNull();
    final existing = await (_db.select(
      _db.reminders,
    )..where((t) => t.itemId.equals(itemId))).get();
    await _sync(itemId, item, existing, await _settings());
  });

  @override
  Future<void> syncAll() async {
    await _db.transaction(() async {
      final settings = await _settings();
      final byItem = <String, List<ReminderRow>>{};
      for (final r in await _db.select(_db.reminders).get()) {
        final id = r.itemId;
        if (id != null) byItem.putIfAbsent(id, () => []).add(r);
      }
      for (final item in await _db.select(_db.items).get()) {
        await _sync(item.id, item, byItem[item.id] ?? const [], settings);
      }
    });
    await notifyChanged();
  }

  @override
  Future<void> notifyChanged() async {
    try {
      await onSynced?.call();
    } on Object {
      // A failing scheduler must not turn a saved item into an error.
    }
  }

  Future<ReminderSettings> _settings() async =>
      ReminderSettings.fromMap(await _db.readSettings());

  Future<void> _sync(
    String itemId,
    ItemRow? item,
    List<ReminderRow> existing,
    ReminderSettings settings,
  ) async {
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
      existing: [
        for (final r in existing)
          if (r.type == 'WARRANTY_AUTO') ?reminderFromRow(r),
      ],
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
