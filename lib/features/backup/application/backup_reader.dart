import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart' hide Sha256;
import 'package:cryptography/cryptography.dart' show Sha256;
import 'package:flutter/services.dart' show RootIsolateToken;
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../../core/crypto/backup_cipher.dart';
import '../../../core/crypto/native_kdf.dart';
import '../../../core/db/app_database.dart';
import '../../../core/files/attachment_processor.dart';
import '../../../core/utils/result.dart';
import '../../../core/utils/ids.dart';
import '../data/backup_isolate.dart';
import '../data/backup_migrator.dart';
import '../domain/backup.dart';
import '../domain/restore.dart';
import 'backup_row_validator.dart';

Future<void> _decryptToFile(
  String from,
  String to,
  String password,
  RootIsolateToken? token,
) async {
  final sink = File(to).openWrite();
  try {
    await sink.addStream(
      BackupCipher(nativeKdf: enableNativeKdf(token))
          .decrypt(File(from).openRead(), password),
    );
    await sink.close();
  } catch (_) {
    // A failed addStream closes the sink; its own error would hide this one.
    await sink.close().catchError((_) {});
    rethrow;
  }
}

String _hex(List<int> bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

Result<RestoreSession> _fail(RestoreError e) =>
    Err(ValidationFailure(e.name, [e]));

/// Caps on declared uncompressed sizes: `archive` inflates up to whatever an
/// entry claims, so a few KB of deflate can ask for gigabytes.
const _maxManifestBytes = 8 << 20;
const _maxTableBytes = 64 << 20;

class _Rejected implements Exception {
  const _Rejected(this.error);

  final RestoreError error;
}

/// What the worker learned from the archive; all of it can cross isolates.
class _Inspected {
  const _Inspected({
    required this.tables,
    required this.damaged,
    required this.usable,
    required this.missing,
    required this.corrupted,
    required this.attachmentsIncluded,
    required this.hasThumbnails,
  });

  final BackupTables tables;
  final int damaged;
  final Map<String, String> usable;
  final List<String> missing;
  final List<String> corrupted;
  final bool attachmentsIncluded;
  final bool hasThumbnails;
}

class BackupReader {
  BackupReader({
    required this.db,
    required this.dir,
    this.migrator = const BackupMigrator(),
  });

  final AppDatabase db;

  final Directory dir;
  final BackupMigrator migrator;

  Future<Result<RestoreSession>> open(File backup, String password) async {
    await dir.create(recursive: true);
    final zip = File(p.join(dir.path, '${const Uuid().v4()}.zip'));
    try {
      final inspected = await _openInWorker(
        backup.path,
        zip.path,
        password,
        migrator,
      );
      return Ok(await _session(zip, inspected));
    } on _Rejected catch (e) {
      await _discard(zip);
      return _fail(e.error);
    } on NotABackupException {
      await _discard(zip);
      return _fail(RestoreError.notABackup);
    } on NewerBackupException {
      await _discard(zip);
      return _fail(RestoreError.newerVersion);
    } on WrongPasswordException {
      await _discard(zip);
      return _fail(RestoreError.wrongPassword);
    } on CorruptBackupException {
      await _discard(zip);
      return _fail(RestoreError.corrupted);
    } on FileSystemException catch (e) {
      await _discard(zip);
      return Err(
        isOutOfSpace(e)
            ? StorageFullFailure(e.message)
            : UnknownFailure(e.toString()),
      );
    } on Object catch (e) {
      await _discard(zip);
      return Err(UnknownFailure(e.toString()));
    }
  }

  Future<void> _discard(File zip) async {
    try {
      if (await zip.exists()) await zip.delete();
    } on FileSystemException {
      return;
    }
  }

  Future<RestoreSession> _session(File zip, _Inspected inspected) async {
    final local = {for (final r in await db.select(db.items).get()) r.id};
    final ids = [
      for (final item in inspected.tables['items'] ?? const []) item['id'],
    ];
    final existing = ids.where(local.contains).length;
    return RestoreSession(
      zip: zip,
      tables: inspected.tables,
      usableFiles: inspected.usable,
      preview: RestorePreview(
        newItems: ids.length - existing,
        existingItems: existing,
        damaged: inspected.damaged,
        missingFiles: inspected.missing,
        corruptedFiles: inspected.corrupted,
        attachmentsIncluded: inspected.attachmentsIncluded,
        hasThumbnails: inspected.hasThumbnails,
      ),
    );
  }
}

/// Decrypts, unzips and hashes on a worker isolate: a backup may hold a
/// gigabyte of files. Top-level so the closure carries only its arguments.
Future<_Inspected> _openInWorker(
  String backup,
  String zip,
  String password,
  BackupMigrator migrator,
) {
  final token = nativeKdfToken();
  return Isolate.run(() async {
    await _decryptToFile(backup, zip, password, token);
    return _inspect(zip, migrator);
  });
}

Future<_Inspected> _inspect(String zip, BackupMigrator migrator) async {
  final input = InputFileStream(zip);
  try {
    final Archive archive;
    try {
      archive = ZipDecoder().decodeStream(input);
    } on Object {
      throw const _Rejected(RestoreError.notABackup);
    }
    final manifestFile = archive.findFile('manifest.json');
    if (manifestFile == null) throw const _Rejected(RestoreError.notABackup);

    if (manifestFile.size > _maxManifestBytes) {
      throw const _Rejected(RestoreError.corrupted);
    }
    final Map<String, dynamic> manifest;
    try {
      manifest = jsonDecode(
        utf8.decode(manifestFile.readBytes()!),
      ) as Map<String, dynamic>;
    } on Object {
      throw const _Rejected(RestoreError.corrupted);
    }
    if (manifest['format'] != backupFormat) {
      throw const _Rejected(RestoreError.notABackup);
    }
    final formatVersion = manifest['formatVersion'];
    final schemaVersion = manifest['schemaVersion'];
    if (formatVersion is! int || schemaVersion is! int) {
      throw const _Rejected(RestoreError.corrupted);
    }
    if (formatVersion > backupFormatVersion ||
        schemaVersion > AppDatabase.latestSchemaVersion) {
      throw const _Rejected(RestoreError.newerVersion);
    }

    final ({BackupTables tables, int damaged}) checked;
    final Map<String, Map<String, dynamic>> listed;
    try {
      checked = dropDamagedRows(
        migrator.migrate(
          _readTables(archive),
          schemaVersion,
          AppDatabase.latestSchemaVersion,
        ),
      );
      listed = {
        for (final f in (manifest['files'] as List? ?? const []))
          (f as Map<String, dynamic>)['id'] as String: f,
      };
    } on Object {
      throw const _Rejected(RestoreError.corrupted);
    }

    final tables = checked.tables;
    final usable = <String, String>{};
    final missing = <String>[];
    final corrupted = <String>[];
    try {
      for (final a in tables['attachments'] ?? const []) {
        final id = a['id'];
        // The id becomes a file name on restore; anything else is a crafted path.
        if (id is! String || !isUuid(id)) {
          throw const _Rejected(RestoreError.corrupted);
        }
        final entry = listed[id];
        if (entry == null) {
          missing.add(id);
          continue;
        }
        // Restore reads files/<id>: hash those bytes, not another entry's.
        if (entry['path'] != 'files/$id') {
          throw const _Rejected(RestoreError.corrupted);
        }
        final file = archive.findFile('files/$id');
        final bytes = file == null || file.size > maxAttachmentBytes
            ? null
            : file.readBytes();
        final hash = bytes == null
            ? null
            : _hex((await Sha256().hash(bytes)).bytes);
        if (hash == null || hash != entry['sha256']) {
          corrupted.add(id);
        } else {
          usable[id] = hash;
        }
      }
    } on Object {
      throw const _Rejected(RestoreError.corrupted);
    }
    return _Inspected(
      tables: tables,
      damaged: checked.damaged,
      usable: usable,
      missing: missing,
      corrupted: corrupted,
      attachmentsIncluded: manifest['attachmentsIncluded'] != false,
      hasThumbnails: listed.values.any((f) => isThumbnailEntry(f, manifest)),
    );
  } finally {
    input.closeSync();
  }
}

/// Whether a manifest file entry holds a thumbnail rather than the original.
/// Older backups had only the global flag, which then covered every file.
bool isThumbnailEntry(
  Map<String, dynamic> entry,
  Map<String, dynamic> manifest,
) => (entry['thumbnail'] ?? manifest['thumbnailsOnly']) == true;

BackupTables _readTables(Archive archive) {
  final tables = <String, List<Map<String, dynamic>>>{};
  for (final f in archive.files) {
    if (!f.isFile ||
        !f.name.startsWith('data/') ||
        !f.name.endsWith('.jsonl')) {
      continue;
    }
    if (f.size > _maxTableBytes) throw const _Rejected(RestoreError.corrupted);
    final name = f.name.substring(5, f.name.length - 6);
    tables[name] = [
      for (final line in const LineSplitter().convert(
        utf8.decode(f.readBytes()!),
      ))
        if (line.trim().isNotEmpty) jsonDecode(line) as Map<String, dynamic>,
    ];
  }
  return tables;
}
