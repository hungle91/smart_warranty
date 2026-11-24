import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart' hide Sha256;
import 'package:cryptography/cryptography.dart' show Sha256;
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../../core/crypto/backup_cipher.dart';
import '../../../core/db/app_database.dart';
import '../../../core/utils/result.dart';
import '../data/backup_isolate.dart';
import '../data/backup_migrator.dart';
import '../domain/backup.dart';
import '../domain/restore.dart';

Future<void> _decryptToFile(String from, String to, String password) async {
  final sink = File(to).openWrite();
  try {
    await sink.addStream(
      BackupCipher().decrypt(File(from).openRead(), password),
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
      await Isolate.run(() => _decryptToFile(backup.path, zip.path, password));
      final result = await _inspect(zip);
      if (result is Err) await _discard(zip);
      return result;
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

  Future<Result<RestoreSession>> _inspect(File zip) async {
    final input = InputFileStream(zip.path);
    try {
      final Archive archive;
      try {
        archive = ZipDecoder().decodeStream(input);
      } on Object {
        return _fail(RestoreError.notABackup);
      }
      final manifestFile = archive.findFile('manifest.json');
      if (manifestFile == null) return _fail(RestoreError.notABackup);

      final Map<String, dynamic> manifest;
      try {
        manifest = jsonDecode(
          utf8.decode(manifestFile.readBytes()!),
        ) as Map<String, dynamic>;
      } on Object {
        return _fail(RestoreError.corrupted);
      }
      if (manifest['format'] != backupFormat) {
        return _fail(RestoreError.notABackup);
      }
      final formatVersion = manifest['formatVersion'];
      final schemaVersion = manifest['schemaVersion'];
      if (formatVersion is! int || schemaVersion is! int) {
        return _fail(RestoreError.corrupted);
      }
      if (formatVersion > backupFormatVersion ||
          schemaVersion > AppDatabase.latestSchemaVersion) {
        return _fail(RestoreError.newerVersion);
      }

      final BackupTables tables;
      final Map<String, Map<String, dynamic>> listed;
      try {
        tables = migrator.migrate(
          _readTables(archive),
          schemaVersion,
          AppDatabase.latestSchemaVersion,
        );
        listed = {
          for (final f in (manifest['files'] as List? ?? const []))
            (f as Map<String, dynamic>)['id'] as String: f,
        };
      } on Object {
        return _fail(RestoreError.corrupted);
      }

      final usable = <String, String>{};
      final missing = <String>[];
      final corrupted = <String>[];
      for (final a in tables['attachments'] ?? const []) {
        final id = a['id'] as String;
        final entry = listed[id];
        if (entry == null) {
          missing.add(id);
          continue;
        }
        final bytes = archive.findFile(entry['path'] as String)?.readBytes();
        final hash = bytes == null
            ? null
            : _hex((await Sha256().hash(bytes)).bytes);
        if (hash == null || hash != entry['sha256']) {
          corrupted.add(id);
        } else {
          usable[id] = hash;
        }
      }

      final local = {for (final r in await db.select(db.items).get()) r.id};
      final ids = [for (final i in tables['items'] ?? const []) i['id']];
      final existing = ids.where(local.contains).length;
      final thumbnailsOnly = manifest['thumbnailsOnly'] == true;
      return Ok(
        RestoreSession(
          zip: zip,
          tables: tables,
          usableFiles: usable,
          thumbnailsOnly: thumbnailsOnly,
          preview: RestorePreview(
            newItems: ids.length - existing,
            existingItems: existing,
            missingFiles: missing,
            corruptedFiles: corrupted,
            attachmentsIncluded: manifest['attachmentsIncluded'] != false,
            thumbnailsOnly: thumbnailsOnly,
          ),
        ),
      );
    } finally {
      input.closeSync();
    }
  }

  BackupTables _readTables(Archive archive) {
    final tables = <String, List<Map<String, dynamic>>>{};
    for (final f in archive.files) {
      if (!f.isFile ||
          !f.name.startsWith('data/') ||
          !f.name.endsWith('.jsonl')) {
        continue;
      }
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
}
