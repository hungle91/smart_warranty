import 'dart:convert';
import 'dart:typed_data';

import '../../../core/crypto/crypto_service.dart';
import '../../../core/db/app_database.dart';
import '../../../core/files/attachment_store.dart';
import '../../../core/utils/result.dart';
import '../../attachments/domain/attachment.dart';
import '../domain/backup.dart';

const _thumbEstimateBytes = 64 * 1024;

BackupEstimate estimateOf(BackupData data, BackupOptions options) {
  final bytes = options.includeFiles
      ? data.files.fold<int>(
          0,
          (sum, f) => sum + (f.thumbnail ? _thumbEstimateBytes : f.size),
        )
      : 0;
  return BackupEstimate(
    items: data.tables['items']?.length ?? 0,
    files: data.files.length,
    bytes: bytes,
  );
}

class DriftBackupSource implements BackupSource {
  DriftBackupSource(this._db, this._crypto, this._store);

  final AppDatabase _db;
  final Result<CryptoService> _crypto;
  final Result<AttachmentStore> _store;

  /// Encrypted or keyed with this phone's secret: not portable.
  static const _deviceItemColumns = [
    'serialEnc',
    'invoiceNoEnc',
    'notesEnc',
    'serialHash',
  ];
  static const _deviceAttachmentColumns = ['blobPath', 'thumbPath'];

  @override
  Future<Result<BackupData>> read(BackupOptions options) async {
    final crypto = _crypto;
    if (crypto is! Ok<CryptoService>) {
      return Err((crypto as Err<CryptoService>).failure);
    }
    return _db.transaction(() async {
      final items = await (_db.select(
        _db.items,
      )..where((t) => t.deletedAt.isNull())).get();
      final liveIds = {for (final i in items) i.id};

      final itemLines = <String>[];
      var skippedFields = 0;
      for (final row in items) {
        final json = row.toJson()
          ..removeWhere((k, _) => _deviceItemColumns.contains(k));
        final fields = [
          ('serial', 'serial_enc', row.serialEnc),
          ('invoiceNo', 'invoice_no_enc', row.invoiceNoEnc),
          ('notes', 'notes_enc', row.notesEnc),
        ];
        for (final (name, column, blob) in fields) {
          if (blob == null) {
            json[name] = null;
            continue;
          }
          final plain = await crypto.value.decryptField(
            blob,
            'items',
            column,
            row.id,
          );
          // One damaged field must not cost the user the whole backup.
          if (plain is Ok<String>) {
            json[name] = plain.value;
          } else {
            json[name] = null;
            skippedFields++;
          }
        }
        itemLines.add(jsonEncode(json));
      }

      final attachments =
          (await (_db.select(
                _db.attachments,
              )..where((t) => t.deletedAt.isNull())).get())
              .where((a) => liveIds.contains(a.itemId))
              .toList();
      final reminders = (await _db.select(_db.reminders).get()).where(
        (r) => r.itemId == null || liveIds.contains(r.itemId),
      );
      final settings = await (_db.select(
        _db.settings,
      )..where((t) => t.key.isIn(backupSettingKeys))).get();

      final files = <BackupFileRef>[];
      if (options.includeFiles) {
        for (final a in attachments) {
          files.add(
            BackupFileRef(
              id: a.id,
              size: a.sizeBytes,
              blobPath: a.blobPath,
              thumbPath: a.thumbPath,
              thumbnail:
                  options.thumbnailsOnly &&
                  a.thumbPath != null &&
                  a.kind == AttachmentKind.photo.code &&
                  a.mimeType.startsWith('image/'),
            ),
          );
        }
      }
      return Ok(
        BackupData(
          schemaVersion: AppDatabase.latestSchemaVersion,
          skippedFields: skippedFields,
          tables: {
            'items': itemLines,
            'categories': [
              for (final r in await _db.select(_db.categories).get())
                jsonEncode(r.toJson()),
            ],
            'rooms': [
              for (final r in await _db.select(_db.rooms).get())
                jsonEncode(r.toJson()),
            ],
            'household_members': [
              for (final r in await _db.select(_db.householdMembers).get())
                jsonEncode(r.toJson()),
            ],
            'attachments': [
              for (final a in attachments)
                jsonEncode(
                  a.toJson()..removeWhere(
                    (k, _) => _deviceAttachmentColumns.contains(k),
                  ),
                ),
            ],
            'reminders': [for (final r in reminders) jsonEncode(r.toJson())],
            'settings': [for (final s in settings) jsonEncode(s.toJson())],
          },
          files: files,
        ),
      );
    });
  }

  @override
  Stream<List<int>> openFile(BackupFileRef file) async* {
    final store = _store;
    if (store is! Ok<AttachmentStore>) {
      throw StateError('attachment store unavailable');
    }
    if (file.thumbnail) {
      final thumb = await store.value.readThumbnail(file.id, file.thumbPath!);
      if (thumb is! Ok<Uint8List>) {
        throw StateError('thumbnail unreadable: ${file.id}');
      }
      yield thumb.value;
    } else {
      yield* store.value.openRead(file.id, file.blobPath);
    }
  }
}
