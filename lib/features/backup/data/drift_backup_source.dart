import 'dart:convert';

import '../../../core/crypto/crypto_service.dart';
import '../../../core/db/app_database.dart';
import '../../../core/files/attachment_store.dart';
import '../../../core/utils/result.dart';
import '../../attachments/domain/attachment.dart';
import '../../service_history/data/drift_claim_repository.dart';
import '../../service_history/data/drift_repair_repository.dart';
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
  static const _deviceEventColumns = [
    'descriptionEnc',
    'referenceEnc',
    'providerEnc',
  ];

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
      final coverages =
          (await (_db.select(
            _db.coverages,
          )..where((t) => t.deletedAt.isNull())).get()).where(
            (c) => liveIds.contains(c.itemId),
          );
      final eventLines = <String>[];
      final events = await (_db.select(
        _db.serviceEvents,
      )..where((t) => t.deletedAt.isNull())).get();
      for (final row in events.where((e) => liveIds.contains(e.itemId))) {
        final json = row.toJson()
          ..removeWhere((k, _) => _deviceEventColumns.contains(k));
        final fields = [
          (
            'description',
            DriftClaimRepository.descriptionColumn,
            row.descriptionEnc,
          ),
          ('reference', DriftClaimRepository.referenceColumn, row.referenceEnc),
          ('provider', DriftRepairRepository.providerColumn, row.providerEnc),
        ];
        for (final (name, column, blob) in fields) {
          final plain = blob == null
              ? null
              : await crypto.value.decryptField(
                  blob,
                  DriftClaimRepository.table,
                  column,
                  row.id,
                );
          json[name] = plain is Ok<String> ? plain.value : null;
          if (blob != null && plain is! Ok<String>) skippedFields++;
        }
        eventLines.add(jsonEncode(json));
      }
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
            'coverages': [for (final c in coverages) jsonEncode(c.toJson())],
            'service_events': eventLines,
            'reminders': [for (final r in reminders) jsonEncode(r.toJson())],
            'settings': [for (final s in settings) jsonEncode(s.toJson())],
          },
          files: files,
        ),
      );
    });
  }

  @override
  Future<BackupFileReader> fileReader() async {
    final store = _store;
    if (store is! Ok<AttachmentStore>) return const _FileReader(null);
    try {
      return _FileReader(await store.value.detachedReader());
    } on Object {
      return const _FileReader(null);
    }
  }
}

class _FileReader implements BackupFileReader {
  const _FileReader(this._files);

  /// Null when the store or its key cannot be used: no file opens then, so
  /// each one is left out of the backup and counted.
  final AttachmentReader? _files;

  @override
  Stream<List<int>> open(BackupFileRef file) async* {
    final files = _files;
    if (files == null) throw StateError('attachment store unavailable');
    if (file.thumbnail) {
      // Whole, so a damaged thumbnail fails before any of it is written.
      yield await files.thumbnail(file.id, file.thumbPath!);
    } else {
      yield* files.blob(file.id, file.blobPath);
    }
  }
}
