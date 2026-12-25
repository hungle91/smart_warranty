import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import '../../../core/db/app_database.dart';
import '../../../core/settings_store.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/result.dart';
import '../../backup/domain/auto_backup.dart';
import 'data_wiper.dart';

/// Recovers from a lost DEK without losing the plain data: what the old key
/// encrypted is dropped, then a new key is stored. Every step can run again,
/// and the key is replaced last, so a reset cut short is retried next launch.
class KeyReset {
  KeyReset({
    required this.db,
    required this.dataDir,
    required this.replaceKey,
    required this.clock,
  });

  final AppDatabase db;
  final Directory dataDir;
  final Future<void> Function() replaceKey;
  final Clock clock;

  Future<Result<void>> call() async {
    try {
      await db.transaction(() async {
        await db
            .update(db.items)
            .write(
              const ItemsCompanion(
                serialEnc: Value(null),
                serialHash: Value(null),
                invoiceNoEnc: Value(null),
                notesEnc: Value(null),
              ),
            );
        await db
            .update(db.serviceEvents)
            .write(
              const ServiceEventsCompanion(
                descriptionEnc: Value(null),
                referenceEnc: Value(null),
                providerEnc: Value(null),
              ),
            );
        await db.delete(db.attachments).go();
        await (db.delete(
          db.settings,
        )..where((t) => t.key.like('draft_item_%'))).go();
        final settings = SettingsStore(db);
        await settings.write(
          keyResetAtKey,
          '${clock().millisecondsSinceEpoch}',
        );
        await settings.write(keyResetNoticeKey, 'true');
        // The files are gone: backups made now would push the ones that
        // still hold them out of the folder. The user lifts this.
        if (await settings.read(AutoBackupConfig.enabledKey) == 'true') {
          await settings.write(AutoBackupConfig.pausedKey, 'true');
        }
      });
      for (final name in DataWiper.attachmentDirs) {
        final d = Directory(p.join(dataDir.path, name));
        if (await d.exists()) await d.delete(recursive: true);
      }
      await replaceKey();
      return const Ok(null);
    } on Object catch (e) {
      return Err(UnknownFailure('key reset failed: $e'));
    }
  }
}
