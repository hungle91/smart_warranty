import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/utils/clock.dart';
import '../../items/domain/dates.dart';
import '../domain/reminder_planner.dart';
import '../domain/reminder_settings.dart';
import '../domain/reminder_sync.dart';
import 'reminder_rows.dart';

/// Brings the stored `WARRANTY_AUTO` and `RETURN_AUTO` reminders in line with
/// what [planWarrantyReminders] and [planReturnReminders] want. Safe to run any
/// number of times.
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
    final window =
        await (_returnWindows()..where((t) => t.itemId.equals(itemId)))
            .getSingleOrNull();
    await _sync(itemId, item, window, existing, await _settings());
  });

  SimpleSelectStatement<$CoveragesTable, CoverageRow> _returnWindows() =>
      _db.select(_db.coverages)
        ..where((t) => t.kind.equals('RETURN_WINDOW') & t.deletedAt.isNull())
        ..orderBy([(t) => OrderingTerm(expression: t.id)])
        ..limit(1);

  @override
  Future<void> syncAll() async {
    await _db.transaction(() async {
      final settings = await _settings();
      final byItem = <String, List<ReminderRow>>{};
      for (final r in await _db.select(_db.reminders).get()) {
        final id = r.itemId;
        if (id != null) byItem.putIfAbsent(id, () => []).add(r);
      }
      // An item has at most one live return window.
      final windows = {
        for (final c
            in await (_db.select(_db.coverages)
                  ..where(
                    (t) =>
                        t.kind.equals('RETURN_WINDOW') & t.deletedAt.isNull(),
                  )
                  // Should a second one exist, the same one wins as in
                  // syncItem: the smallest id is written last.
                  ..orderBy([(t) => OrderingTerm.desc(t.id)]))
                .get())
          c.itemId: c,
      };
      for (final item in await _db.select(_db.items).get()) {
        await _sync(
          item.id,
          item,
          windows[item.id],
          byItem[item.id] ?? const [],
          settings,
        );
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
    CoverageRow? returnWindow,
    List<ReminderRow> existing,
    ReminderSettings settings,
  ) async {
    final now = _clock();
    final enabled =
        item != null &&
        item.deletedAt == null &&
        item.remindersEnabled &&
        settings.enabled;
    final known = [for (final r in existing) ?reminderFromRow(r)];
    final plans = [
      planWarrantyReminders(
        itemId: itemId,
        warrantyEnd: item?.coverageEnd,
        offsets: _offsetsOf(item?.reminderOffsetsOverride) ?? settings.offsets,
        enabled: enabled,
        timeOfDay: settings.timeOfDay,
        today: toEpochDay(now),
        now: now.toUtc(),
        existing: known,
      ),
      planReturnReminders(
        itemId: itemId,
        coverageId: returnWindow?.id,
        returnEnd: returnWindow?.endDate,
        enabled: enabled,
        timeOfDay: settings.timeOfDay,
        today: toEpochDay(now),
        now: now.toUtc(),
        existing: known,
      ),
    ];
    for (final plan in plans) {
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
