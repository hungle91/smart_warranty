import 'dart:io';

import 'package:flutter/services.dart';

import '../../../core/utils/result.dart';
import '../domain/backup.dart';

/// Opens the system "save as" picker and copies the file in blocks, so a large
/// backup never has to cross the channel in one piece.
class PlatformBackupSaver implements BackupSaver {
  const PlatformBackupSaver();

  static const _channel = MethodChannel('com.xocami.smart_warranty/storage');

  @override
  Future<Result<String?>> save(File file, String fileName) async {
    try {
      final uri = await _channel.invokeMethod<String>('saveToDocument', {
        'source': file.path,
        'fileName': fileName,
      });
      return Ok(uri);
    } on PlatformException catch (e) {
      return Err(UnknownFailure(e.message));
    } on MissingPluginException {
      return const Err(UnknownFailure('no save picker on this platform'));
    }
  }
}
