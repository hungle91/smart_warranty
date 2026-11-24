import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';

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
}
