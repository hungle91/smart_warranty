import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:smart_warranty/core/files/attachment_processor.dart';
import 'package:smart_warranty/core/files/temp_dirs.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/attachments/data/system_attachment_picker.dart';
import 'package:smart_warranty/features/attachments/domain/attachment_picker.dart';

class _Images extends ImagePicker {
  _Images(this.path);

  final String path;
  double? maxWidth;

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    this.maxWidth = maxWidth;
    return XFile(path);
  }
}

/// What `image_picker` does on iOS, which never loses a photo.
class _NoLostData extends ImagePicker {
  @override
  Future<LostDataResponse> retrieveLostData() =>
      throw UnimplementedError('getLostData() has not been implemented.');
}

void main() {
  late Directory cache;

  setUp(() => cache = Directory.systemTemp.createTempSync('picker_test'));
  tearDown(() => cache.deleteSync(recursive: true));

  SystemAttachmentPicker picker(String path) => SystemAttachmentPicker(
    images: _Images(path),
    tempDirs: () async => TempDirs(cache),
  );

  test('reads the camera copy and deletes it', () async {
    final copy = File(
      p.join(cache.path, '0b8f3a52-9c1e-4d2a-8f61-3c2e9a7b1d401.jpg'),
    )..writeAsBytesSync([1, 2, 3]);
    final r = await picker(copy.path).pick(PickSource.camera);
    expect((r as Ok<PickedInput?>).value!.bytes, [1, 2, 3]);
    expect(copy.existsSync(), isFalse);
  });

  test('deletes a gallery copy that is too large, with its folder', () async {
    final folder = Directory(
      p.join(cache.path, '0b8f3a52-9c1e-4d2a-8f61-3c2e9a7b1d40'),
    )..createSync();
    final copy = File(p.join(folder.path, 'big.jpg'))..createSync();
    final raf = copy.openSync(mode: FileMode.write)
      ..truncateSync(maxAttachmentBytes + 1);
    raf.closeSync();
    final r = await picker(copy.path).pick(PickSource.gallery);
    expect(r, isA<Err<PickedInput?>>());
    expect(folder.existsSync(), isFalse);
  });

  test('asks the plugin to scale the photo down before it is read', () async {
    final copy = File(
      p.join(cache.path, '0b8f3a52-9c1e-4d2a-8f61-3c2e9a7b1d402.jpg'),
    )..writeAsBytesSync([1]);
    final images = _Images(copy.path);
    await SystemAttachmentPicker(
      images: images,
      tempDirs: () async => TempDirs(cache),
    ).pick(PickSource.gallery);
    expect(images.maxWidth, 4000);
  });

  test('a platform that cannot lose a photo has nothing to return', () async {
    final r = await SystemAttachmentPicker(
      images: _NoLostData(),
      tempDirs: () async => TempDirs(cache),
    ).retrieveLost();
    expect((r as Ok<PickedInput?>).value, isNull);
  });
}
