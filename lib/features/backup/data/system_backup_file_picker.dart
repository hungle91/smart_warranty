import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';

import '../../../core/files/temp_dirs.dart';
import '../../../core/utils/result.dart';
import '../domain/restore.dart';

class SystemBackupFilePicker implements BackupFilePicker {
  const SystemBackupFilePicker();

  @override
  Future<Result<File?>> pick() async {
    try {
      final file = await FilePicker.pickFile();
      final path = file?.path;
      return Ok(path == null ? null : File(path));
    } on PlatformException catch (e) {
      return Err(UnknownFailure(e.message));
    } on Exception catch (e) {
      return Err(UnknownFailure('$e'));
    }
  }

  @override
  Future<void> discard(File file) async {
    try {
      await (await TempDirs.current()).deletePickedCopy(file.path);
    } on Exception {
      return;
    }
  }
}
