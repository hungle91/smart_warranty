import '../../../core/db/app_database.dart';
import '../application/pending_capture_store.dart';
import '../domain/attachment.dart';

class SettingsPendingCaptureStore implements PendingCaptureStore {
  SettingsPendingCaptureStore(this._db);

  final AppDatabase _db;

  static const _key = 'pending_capture';

  @override
  Future<PendingCapture?> load() async {
    final row = await (_db.select(
      _db.settings,
    )..where((t) => t.key.equals(_key))).getSingleOrNull();
    final parts = row?.value.split('|');
    if (parts == null || parts.length != 2) return null;
    return PendingCapture(
      formKey: parts[0],
      kind: AttachmentKind.fromCode(parts[1]),
    );
  }

  @override
  Future<void> save(PendingCapture capture) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(
        SettingsCompanion.insert(
          key: _key,
          value: '${capture.formKey}|${capture.kind.code}',
        ),
      );

  @override
  Future<void> clear() =>
      (_db.delete(_db.settings)..where((t) => t.key.equals(_key))).go();
}
