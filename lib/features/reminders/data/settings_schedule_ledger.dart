import 'dart:convert';

import '../../../core/db/app_database.dart';
import '../domain/notification_ports.dart';

class SettingsScheduleLedger implements ScheduleLedger {
  SettingsScheduleLedger(this._db);

  final AppDatabase _db;

  static const key = 'notif_scheduled';

  @override
  Future<Map<int, String>> read() async {
    final row = await (_db.select(
      _db.settings,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    if (row == null) return {};
    try {
      final decoded = jsonDecode(row.value) as Map<String, dynamic>;
      return {
        for (final e in decoded.entries) int.parse(e.key): e.value as String,
      };
    } on Object {
      return {};
    }
  }

  @override
  Future<void> write(Map<int, String> scheduled) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(
        SettingsCompanion.insert(
          key: key,
          value: jsonEncode({
            for (final e in scheduled.entries) '${e.key}': e.value,
          }),
        ),
      );
}
