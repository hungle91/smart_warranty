import 'dart:typed_data';

import '../../../core/utils/result.dart';

const csvMaxBytes = 5 * 1024 * 1024;

enum CsvFileError { tooLarge, unreadable, empty }

class CsvPicked {
  const CsvPicked(this.name, this.bytes);

  final String name;
  final Uint8List bytes;
}

abstract interface class CsvFilePicker {
  /// Ok(null) when the user closes the dialog. Failures carry a
  /// [CsvFileError] in [ValidationFailure.errors].
  Future<Result<CsvPicked?>> pick();
}
