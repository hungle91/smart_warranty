import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/files/attachment_store.dart';
import '../../../core/providers.dart';

import '../../../core/utils/result.dart';
import '../domain/attachment.dart';
import '../providers.dart';

typedef FileSharer = Future<void> Function(
  File file, {
  required String name,
  required String mimeType,
});

/// Decrypted copies handed to the share sheet. They are only removed when the
/// viewer closes: the receiving app may read the file after the sheet returns.
final attachmentShareProvider =
    NotifierProvider.autoDispose<AttachmentShareController, int>(
      AttachmentShareController.new,
    );

class AttachmentShareController extends Notifier<int> {
  final _copies = <File>[];

  @override
  int build() {
    ref.onDispose(() {
      for (final f in _copies) {
        try {
          f.deleteSync();
        } on FileSystemException {
          continue;
        }
      }
    });
    return 0;
  }

  /// Returns the failure to show, or null on success.
  Future<AppFailure?> share(Attachment a) async {
    final store = ref.read(attachmentStoreProvider);
    final sharer = ref.read(fileSharerProvider);
    if (store is! Ok<AttachmentStore>) {
      return (store as Err<AttachmentStore>).failure;
    }
    final copy = await store.value.readToCache(
      a.id,
      a.blobPath,
      a.isPdf ? 'pdf' : 'jpg',
    );
    if (copy is! Ok<File>) return (copy as Err<File>).failure;
    final file = copy.value;
    if (!ref.mounted) {
      try {
        file.deleteSync();
      } on FileSystemException {
        return null;
      }
      return null;
    }
    _copies.add(file);
    if (ref.mounted) state = _copies.length;
    try {
      await sharer(file, name: a.fileName, mimeType: a.mimeType);
      return null;
    } on Exception catch (e) {
      return UnknownFailure('$e');
    }
  }
}
