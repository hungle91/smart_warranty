import 'dart:typed_data';

import '../../../core/utils/result.dart';
import 'attachment.dart';

enum PickSource { camera, gallery, pdf }

class PickedInput {
  const PickedInput({
    required this.name,
    required this.bytes,
    required this.source,
  });

  final String name;
  final Uint8List bytes;
  final AttachmentSource source;
}

abstract interface class AttachmentPicker {
  Future<Result<PickedInput?>> pick(PickSource source);

  /// Android may kill the app while the camera is open; this returns the
  /// photo that was taken, if any.
  Future<Result<PickedInput?>> retrieveLost();
}
