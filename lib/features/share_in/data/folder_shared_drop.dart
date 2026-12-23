import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../../../core/files/attachment_processor.dart';
import '../../../core/files/temp_dirs.dart';
import '../../../core/utils/clock.dart';
import '../application/shared_batch.dart';

/// Reads the folder the platform side fills: `ShareActivity.kt` on Android.
/// A share extension on iOS has to write the same layout: one folder per share
/// named `<millis>_<files left out>_<uuid>`, holding `<index>_<display name>`.
/// A folder whose name starts with a dot is not ready, or already claimed.
/// The platform side takes at most 10 files, turns images into JPEG with a
/// longest edge of 4000 px, copies other files up to one byte past
/// [maxAttachmentBytes], and leaves a file it cannot read empty.
class FolderSharedDrop implements SharedDrop {
  const FolderSharedDrop(
    this.root,
    this.clock, {
    this.maxAge = sharedFilesMaxAge,
  });

  final Directory root;
  final Clock clock;
  final Duration maxAge;

  static final _batchName = RegExp(r'^(\d+)_(\d+)_');
  static final _filePrefix = RegExp(r'^\d+_');

  @override
  Future<List<SharedBatch>> pending() async {
    if (!await root.exists()) return const [];
    final found = <(int, Directory, int)>[];
    await for (final dir in root.list()) {
      final match = _batchName.firstMatch(p.basename(dir.path));
      if (dir is! Directory || match == null) continue;
      final millis = int.parse(match.group(1)!);
      final at = DateTime.fromMillisecondsSinceEpoch(millis);
      if (clock().difference(at) >= maxAge) continue;
      found.add((millis, dir, int.parse(match.group(2)!)));
    }
    found.sort((a, b) => a.$1.compareTo(b.$1));
    return [for (final (_, dir, over) in found) await _batch(dir, over)];
  }

  @override
  Future<SharedBatch?> claim(SharedBatch batch) async {
    try {
      final claimed = await _dir(batch)
          .rename(p.join(root.path, '$claimedSharePrefix${batch.id}'));
      final moved = await _batch(claimed, 0);
      return SharedBatch(
        id: moved.id,
        files: moved.files,
        leftOut: batch.leftOut,
      );
    } on FileSystemException {
      return null;
    }
  }

  @override
  Future<void> discard(SharedBatch batch) async {
    try {
      await _dir(batch).delete(recursive: true);
    } on FileSystemException {
      // The temp cleanup removes what is left.
    }
  }

  Directory _dir(SharedBatch batch) => Directory(p.join(root.path, batch.id));

  Future<SharedBatch> _batch(Directory dir, int over) async {
    final files = [
      await for (final f in dir.list())
        if (f is File) f,
    ]..sort((a, b) => a.path.compareTo(b.path));
    final usable = [
      for (final f in files)
        if (await _usable(f)) f,
    ];
    return SharedBatch(
      id: p.basename(dir.path),
      files: [
        for (final f in usable)
          SharedFile(
            name: p.basename(f.path).replaceFirst(_filePrefix, ''),
            read: () => _take(f),
          ),
      ],
      leftOut: over + files.length - usable.length,
    );
  }

  Future<bool> _usable(File file) async {
    try {
      final size = await file.length();
      if (size == 0 || size > maxAttachmentBytes) return false;
      final head = BytesBuilder();
      await file.openRead(0, 12).forEach(head.add);
      return isSupportedAttachment(head.takeBytes());
    } on FileSystemException {
      return false;
    }
  }

  /// The plaintext copy is of no use once read.
  Future<Uint8List?> _take(File file) async {
    try {
      final bytes = await file.readAsBytes();
      await file.delete();
      return bytes;
    } on FileSystemException {
      return null;
    }
  }
}
