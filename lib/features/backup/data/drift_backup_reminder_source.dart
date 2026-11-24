import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../domain/backup_reminder.dart';

class DriftBackupReminderSource implements BackupReminderSource {
  DriftBackupReminderSource(this._db);

  final AppDatabase _db;

  @override
  Future<LiveItemStats> liveItems() async {
    final count = _db.items.id.count();
    final oldest = _db.items.createdAt.min();
    final row =
        await (_db.selectOnly(_db.items)
              ..addColumns([count, oldest])
              ..where(_db.items.deletedAt.isNull()))
            .getSingle();
    final created = row.read(oldest);
    return LiveItemStats(
      items: row.read(count) ?? 0,
      oldest: created == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(created, isUtc: true),
    );
  }
}
