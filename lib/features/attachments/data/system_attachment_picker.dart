import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/files/attachment_processor.dart';
import '../../../core/utils/result.dart';
import '../domain/attachment.dart';
import '../domain/attachment_picker.dart';

/// System camera, Photo Picker and SAF: none of them needs a storage permission.
class SystemAttachmentPicker implements AttachmentPicker {
  SystemAttachmentPicker({ImagePicker? images})
    : _images = images ?? ImagePicker();

  final ImagePicker _images;

  @override
  Future<Result<PickedInput?>> pick(PickSource source) async {
    try {
      switch (source) {
        case PickSource.camera || PickSource.gallery:
          final camera = source == PickSource.camera;
          final file = await _images.pickImage(
            source: camera ? ImageSource.camera : ImageSource.gallery,
          );
          if (file == null) return const Ok(null);
          return await _read(
            file.name,
            await file.length(),
            file.readAsBytes,
            camera ? AttachmentSource.camera : AttachmentSource.gallery,
          );
        case PickSource.pdf:
          final file = await FilePicker.pickFile(
            type: FileType.custom,
            allowedExtensions: const ['pdf'],
          );
          if (file == null) return const Ok(null);
          return await _read(
            file.name,
            await file.length(),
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
        file.name,
        await file.length(),
        file.readAsBytes,
        AttachmentSource.camera,
      );
    } on Exception catch (e) {
      return Err(UnknownFailure('$e'));
    }
  }

  Future<Result<PickedInput?>> _read(
    String name,
    int? size,
    Future<Uint8List> Function() read,
    AttachmentSource origin,
  ) async {
    if (size == null) return const Err(UnknownFailure('file size unknown'));
    if (size > maxAttachmentBytes) {
      return const Err(
        ValidationFailure('too large', [AttachmentError.tooLarge]),
      );
    }
    return Ok(PickedInput(name: name, bytes: await read(), source: origin));
  }
}
