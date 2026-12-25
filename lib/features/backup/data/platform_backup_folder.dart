import 'dart:io';

import 'package:flutter/services.dart';

import '../../../core/utils/result.dart';
import '../domain/backup_folder.dart';

class PlatformBackupFolder implements BackupFolder {
  const PlatformBackupFolder();

  static const _channel = MethodChannel(
    'com.xocami.smart_warranty/backup_folder',
  );

  @override
  Future<Result<BackupFolderInfo?>> pick() => _guard(() async {
    final map = await _channel.invokeMapMethod<String, Object?>('pick');
    return map == null ? null : _info(map);
  });

  @override
  Future<Result<BackupFolderInfo>> describe(String token) => _guard(
    () async => _info(
      (await _channel.invokeMapMethod<String, Object?>('describe', {
        'token': token,
      }))!,
    ),
  );

  @override
  Future<Result<BackupFolderFile>> copyIn(
    String token,
    File source,
    String name,
  ) => _guard(
    () async => _file(
      (await _channel.invokeMapMethod<String, Object?>('copyIn', {
        'token': token,
        'source': source.path,
        'name': name,
      }))!,
    ),
  );

  @override
  Future<Result<List<BackupFolderFile>>> list(String token) => _guard(() async {
    final rows = await _channel.invokeListMethod<Map<Object?, Object?>>(
      'list',
      {'token': token},
    );
    return [
      for (final row in rows ?? const <Map<Object?, Object?>>[])
        _file(row.cast<String, Object?>()),
    ];
  });

  @override
  Future<Result<void>> delete(String token, String name) => _guard(
    () => _channel.invokeMethod<bool>('delete', {'token': token, 'name': name}),
  );

  @override
  Future<void> release(String token) async {
    try {
      await _channel.invokeMethod<void>('release', {'token': token});
    } on Object {
      // Nothing to give back, or no way to.
    }
  }

  static Future<Result<T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Ok(await call());
    } on PlatformException catch (e) {
      final text = e.message ?? e.code;
      return Err(switch (e.code) {
        'no_access' => PermissionDeniedFailure(text),
        'not_found' => NotFoundFailure(text),
        'no_space' => StorageFullFailure(text),
        _ => UnknownFailure(text),
      });
    } on Object catch (e) {
      // No plugin on this platform, or an answer that breaks the contract.
      return Err(UnknownFailure('$e'));
    }
  }

  static BackupFolderInfo _info(Map<String, Object?> map) => BackupFolderInfo(
    token: map['token']! as String,
    name: map['name']! as String,
    // An unknown place counts as the phone itself, the careful reading.
    place: switch (map['place']) {
      'removable' => BackupPlace.removable,
      'app' => BackupPlace.app,
      _ => BackupPlace.device,
    },
    provider: map['provider'] as String? ?? '',
  );

  static BackupFolderFile _file(Map<String, Object?> map) {
    final modified = map['modified'] as int?;
    return BackupFolderFile(
      name: map['name']! as String,
      bytes: map['bytes'] as int?,
      modifiedAt: modified == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(modified),
    );
  }
}
