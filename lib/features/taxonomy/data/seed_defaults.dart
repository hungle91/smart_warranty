import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/utils/clock.dart';
import '../domain/default_classifiers.dart';

const defaultsSeededKey = 'defaults_seeded';

Future<void> seedDefaults(AppDatabase db, Clock clock) =>
    db.transaction(() async {
      final done = await (db.select(
        db.settings,
      )..where((t) => t.key.equals(defaultsSeededKey))).getSingleOrNull();
      if (done != null) return;

      final now = clock().millisecondsSinceEpoch;
      await db.batch((b) {
        b.insertAll(db.categories, [
          for (final (i, c) in defaultCategories.indexed)
            CategoriesCompanion.insert(
              id: c.id,
              iconKey: c.iconKey,
              createdAt: now,
              isSystem: const Value(true),
              sortOrder: Value(i * 10),
            ),
        ]);
        b.insertAll(db.rooms, [
          for (final (i, r) in defaultRooms.indexed)
            RoomsCompanion.insert(
              id: r.id,
              iconKey: r.iconKey,
              createdAt: now,
              isSystem: const Value(true),
              sortOrder: Value(i * 10),
            ),
        ]);
      });
      await db
          .into(db.settings)
          .insert(SettingsCompanion.insert(key: defaultsSeededKey, value: '1'));
    });
