import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/files/attachment_processor.dart';
import '../../../core/files/temp_dirs.dart';
import '../../../core/utils/result.dart';
import '../domain/attachment.dart';
import '../domain/attachment_picker.dart';

/// Scaled natively before decoding: a 100 MP photo never reaches Dart or ML Kit.
const _maxPickedEdge = 4000.0;

/// System camera, Photo Picker and SAF: none of them needs a storage permission.
class SystemAttachmentPicker implements AttachmentPicker {
  SystemAttachmentPicker({
    ImagePicker? images,
    this._tempDirs = TempDirs.current,
  }) : _images = images ?? ImagePicker();

  final ImagePicker _images;
  final Future<TempDirs> Function() _tempDirs;

  @override
  Future<Result<PickedInput?>> pick(PickSource source) async {
    try {
      switch (source) {
        case PickSource.camera || PickSource.gallery:
          final camera = source == PickSource.camera;
          final file = await _images.pickImage(
            source: camera ? ImageSource.camera : ImageSource.gallery,
            maxWidth: _maxPickedEdge,
            maxHeight: _maxPickedEdge,
            imageQuality: 90,
          );
          if (file == null) return const Ok(null);
          return await _read(
            file.path,
            file.name,
            file.length,
            file.readAsBytes,
            camera ? AttachmentSource.camera : AttachmentSource.gallery,
          );
        case PickSource.pdf:
          final file = await FilePicker.pickFile(
            type: FileType.custom,
            allowedExtensions: const ['pdf'],
          );
          final path = file?.path;
          if (file == null || path == null) return const Ok(null);
          return await _read(
            path,
            file.name,
            file.length,
            file.readAsBytes,
            AttachmentSource.file,
          );
      }
    } on PlatformException catch (e) {
      return Err(UnknownFailure(e.message));
    } on Exception catch (e) {
      return Err(UnknownFailure('$e'));
    }
  }

  @override
  Future<Result<PickedInput?>> retrieveLost() async {
    try {
      final lost = await _images.retrieveLostData();
      final file = lost.file;
      if (lost.isEmpty || file == null) return const Ok(null);
      return await _read(
        file.path,
        file.name,
        file.length,
        file.readAsBytes,
        AttachmentSource.camera,
      );
    } on UnimplementedError {
      // Only Android loses the photo when it kills the app.
      return const Ok(null);
    } on Exception catch (e) {
      return Err(UnknownFailure('$e'));
    }
  }

  /// The plugins leave an unencrypted copy (EXIF and GPS included) in the
  /// cache; it is deleted however reading ends.
  Future<Result<PickedInput?>> _read(
    String path,
    String name,
    FutureOr<int?> Function() length,
    Future<Uint8List> Function() read,
    AttachmentSource origin,
  ) async {
    final temp = await _tempDirs();
    try {
      final size = await length();
      if (size == null) return const Err(UnknownFailure('file size unknown'));
      if (size > maxAttachmentBytes) {
        return const Err(
          ValidationFailure('too large', [AttachmentError.tooLarge]),
        );
      }
      return Ok(PickedInput(name: name, bytes: await read(), source: origin));
    } finally {
      await temp.deletePickedCopy(path);
    }
  }
}
