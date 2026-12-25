import 'dart:io';
import 'dart:typed_data';

import 'package:smart_warranty/core/crypto/backup_key.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/backup/domain/auto_backup.dart';
import 'package:smart_warranty/features/backup/domain/backup_folder.dart';

/// A folder held in memory: file name to size. Set [failure] to make every
/// call fail with it, or one of the others to break a single step.
class FakeBackupFolder implements BackupFolder {
  FakeBackupFolder({this.place = BackupPlace.device});

  static const token = 'folder-token';

  final BackupPlace place;
  final files = <String, int>{};
  AppFailure? failure;
  AppFailure? copyFailure;
  AppFailure? listFailure;

  /// Files that cannot be removed.
  final stuck = <String>{};

  /// What the folder says it holds of a copy, when not all of it.
  int? keptBytes;

  /// The name the folder gives a copy, when not the one asked for.
  String Function(String name)? renamed;

  /// What the picker gives back in place of [info]; `() => null` is a user
  /// who picked nothing.
  BackupFolderInfo? Function()? picked;
  final releasedTokens = <String>[];

  bool get released => releasedTokens.isNotEmpty;

  BackupFolderInfo get info =>
      BackupFolderInfo(token: token, name: 'Backups', place: place);

  @override
  Future<Result<BackupFolderInfo?>> pick() async =>
      failure == null ? Ok(picked == null ? info : picked!()) : Err(failure!);

  @override
  Future<Result<BackupFolderInfo>> describe(String token) async =>
      failure == null ? Ok(info) : Err(failure!);

  @override
  Future<Result<BackupFolderFile>> copyIn(
    String token,
    File source,
    String name,
  ) async {
    if (failure ?? copyFailure case final f?) return Err(f);
    final stored = renamed?.call(name) ?? name;
    final bytes = keptBytes ?? await source.length();
    files[stored] = bytes;
    return Ok(BackupFolderFile(name: stored, bytes: bytes));
  }

  @override
  Future<Result<List<BackupFolderFile>>> list(String token) async {
    if (failure ?? listFailure case final f?) return Err(f);
    return Ok([
      for (final e in files.entries)
        BackupFolderFile(name: e.key, bytes: e.value),
    ]);
  }

  @override
  Future<Result<void>> delete(String token, String name) async {
    if (failure case final f?) return Err(f);
    if (stuck.contains(name)) return const Err(UnknownFailure('stuck'));
    files.remove(name);
    return const Ok(null);
  }

  @override
  Future<void> release(String token) async => releasedTokens.add(token);
}

/// A key that stands for a password: [seed] tells two of them apart.
BackupKey fakeBackupKey(int seed) => BackupKey(
  bytes: Uint8List.fromList(List.filled(32, seed)),
  salt: Uint8List.fromList(List.filled(16, seed)),
  iterations: 1000,
);

class FakeBackupKeyVault implements BackupKeyVault {
  Result<BackupKey?> kept = const Ok(null);
  AppFailure? writeFailure;

  @override
  Future<Result<BackupKey?>> read() async => kept;

  @override
  Future<Result<void>> write(BackupKey key) async {
    if (writeFailure case final f?) return Err(f);
    kept = Ok(key);
    return const Ok(null);
  }

  @override
  Future<Result<void>> delete() async {
    kept = const Ok(null);
    return const Ok(null);
  }
}
