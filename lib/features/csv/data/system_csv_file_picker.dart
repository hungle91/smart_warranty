import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;

import '../../../core/files/temp_dirs.dart';
import '../../../core/utils/result.dart';
import '../domain/csv_file_picker.dart';

class SystemCsvFilePicker implements CsvFilePicker {
  const SystemCsvFilePicker();

  @override
  Future<Result<CsvPicked?>> pick() async {
    try {
      final picked = await FilePicker.pickFile();
      final path = picked?.path;
      if (path == null) return const Ok(null);
      final temp = await TempDirs.current();
      try {
        final file = File(path);
        if (await file.length() > csvMaxBytes) {
          return const Err(ValidationFailure(null, [CsvFileError.tooLarge]));
        }
        return Ok(CsvPicked(p.basename(path), await file.readAsBytes()));
      } finally {
        await temp.deletePickedCopy(path);
      }
    } on Object {
      return const Err(ValidationFailure(null, [CsvFileError.unreadable]));
    }
  }
}
