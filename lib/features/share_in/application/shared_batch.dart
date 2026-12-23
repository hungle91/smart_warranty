import 'dart:typed_data';

import '../../attachments/domain/attachment.dart';
import '../../attachments/domain/attachment_picker.dart';

/// One file of a share, read only when it is needed: ten of them may hold
/// 250 MB.
class SharedFile {
  const SharedFile({required this.name, required this.read});

  final String name;

  /// Null when the file is gone.
  final Future<Uint8List?> Function() read;

  Future<PickedInput?> take() async {
    final bytes = await read();
    return bytes == null
        ? null
        : PickedInput(
            name: name,
            bytes: bytes,
            source: AttachmentSource.shareIntent,
          );
  }
}

/// The files of one share from another app.
class SharedBatch {
  const SharedBatch({
    required this.id,
    required this.files,
    required this.leftOut,
  });

  final String id;
  final List<SharedFile> files;

  /// Files over the limit per share, too large, unreadable or of another type.
  final int leftOut;
}

/// Where the platform side leaves shared files until the user decides.
abstract interface class SharedDrop {
  /// Oldest first.
  Future<List<SharedBatch>> pending();

  /// Takes a batch out of [pending]; null when its files are gone.
  Future<SharedBatch?> claim(SharedBatch batch);

  Future<void> discard(SharedBatch batch);
}
