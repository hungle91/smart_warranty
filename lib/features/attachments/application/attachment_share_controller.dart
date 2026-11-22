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
final attachmentShareProvider = Provider.autoDispose<AttachmentShare>((ref) {
  final share = AttachmentShare(
    store: ref.watch(attachmentStoreProvider),
    sharer: ref.watch(fileSharerProvider),
  );
  ref.onDispose(share.dispose);
  return share;
});

class AttachmentShare {
  AttachmentShare({required this.store, required this.sharer});

  final Result<AttachmentStore> store;
  final FileSharer sharer;
  final _copies = <File>[];
  var _disposed = false;

  void dispose() {
    _disposed = true;
    _copies
      ..forEach(_delete)
      ..clear();
  }

  /// Returns the failure to show, or null on success.
  Future<AppFailure?> share(Attachment a) async {
    final s = store;
    if (s is! Ok<AttachmentStore>) return (s as Err<AttachmentStore>).failure;
    final copy = await s.value.readToCache(
      a.id,
      a.blobPath,
      a.isPdf ? 'pdf' : 'jpg',
    );
    if (copy is! Ok<File>) return (copy as Err<File>).failure;
    final file = copy.value;
    if (_disposed) {
      _delete(file);
      return null;
    }
    _copies.add(file);
    try {
      await sharer(file, name: a.fileName, mimeType: a.mimeType);
      return null;
    } on Exception catch (e) {
      return UnknownFailure('$e');
    }
  }

  static void _delete(File f) {
    try {
      f.deleteSync();
    } on FileSystemException {
      return;
    }
  }
}
