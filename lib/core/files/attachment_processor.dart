import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../utils/result.dart';
import 'pdf_rasterizer.dart';

enum AttachmentError { tooLarge, unsupportedType, corrupt }

const maxAttachmentBytes = 25 * 1024 * 1024;
const _maxEdge = 1600;
const _thumbEdge = 256;
const maxImagePixels = 50 * 1000 * 1000;

class ProcessedAttachment {
  const ProcessedAttachment({
    required this.bytes,
    required this.mimeType,
    this.thumbnail,
  });

  final Uint8List bytes;
  final String mimeType;
  final Uint8List? thumbnail;
}

class AttachmentProcessor {
  const AttachmentProcessor(this._rasterizer);

  final PdfRasterizer _rasterizer;

  Future<Result<ProcessedAttachment>> process(Uint8List input) async {
    if (input.length > maxAttachmentBytes) {
      return _fail(AttachmentError.tooLarge);
    }
    if (isPdf(input)) return Ok(await _pdf(input));
    if (_imageMime(input) == null) {
      return _fail(AttachmentError.unsupportedType);
    }
    try {
      final (bytes, thumb) = await Isolate.run(() => _processImage(input));
      return Ok(
        ProcessedAttachment(
          bytes: bytes,
          mimeType: 'image/jpeg',
          thumbnail: thumb,
        ),
      );
    } on _CorruptImage {
      return _fail(AttachmentError.corrupt);
    }
  }

  /// For bytes kept as they are, as a restore does: the checks of [process]
  /// and a thumbnail, without encoding the image again.
  Future<Result<ProcessedAttachment>> describe(Uint8List input) async {
    if (input.length > maxAttachmentBytes) {
      return _fail(AttachmentError.tooLarge);
    }
    if (isPdf(input)) return Ok(await _pdf(input));
    final mimeType = _imageMime(input);
    if (mimeType == null) return _fail(AttachmentError.unsupportedType);
    try {
      final thumb = await Isolate.run(() => _thumbnailOfImage(input));
      return Ok(
        ProcessedAttachment(bytes: input, mimeType: mimeType, thumbnail: thumb),
      );
    } on _CorruptImage {
      return _fail(AttachmentError.corrupt);
    }
  }

  Future<ProcessedAttachment> _pdf(Uint8List input) async {
    Uint8List? thumb;
    try {
      final png = await _rasterizer.firstPage(input);
      if (png != null) thumb = await Isolate.run(() => _thumbnailOf(png));
    } catch (_) {
      thumb = null;
    }
    return ProcessedAttachment(
      bytes: input,
      mimeType: 'application/pdf',
      thumbnail: thumb,
    );
  }

  Result<ProcessedAttachment> _fail(AttachmentError e) =>
      Err(ValidationFailure(e.name, [e]));
}

class _CorruptImage implements Exception {
  const _CorruptImage();
}

bool isPdf(Uint8List b) =>
    b.length >= 5 &&
    b[0] == 0x25 &&
    b[1] == 0x50 &&
    b[2] == 0x44 &&
    b[3] == 0x46 &&
    b[4] == 0x2D;

/// Whether [head], the first 12 bytes of a file, is of a type [AttachmentProcessor]
/// takes.
bool isSupportedAttachment(Uint8List head) =>
    isPdf(head) || _imageMime(head) != null;

String? _imageMime(Uint8List b) {
  if (b.length < 12) return null;
  final jpeg = b[0] == 0xFF && b[1] == 0xD8 && b[2] == 0xFF;
  final png = b[0] == 0x89 && b[1] == 0x50 && b[2] == 0x4E && b[3] == 0x47;
  final webp =
      b[0] == 0x52 &&
      b[1] == 0x49 &&
      b[2] == 0x46 &&
      b[3] == 0x46 &&
      b[8] == 0x57 &&
      b[9] == 0x45 &&
      b[10] == 0x42 &&
      b[11] == 0x50;
  if (jpeg) return 'image/jpeg';
  if (png) return 'image/png';
  return webp ? 'image/webp' : null;
}

/// Width times height read from the header alone; null when it is not a
/// decodable image.
int? imagePixels(Uint8List bytes) {
  try {
    final info = img.findDecoderForData(bytes)?.startDecode(bytes);
    return info == null ? null : info.width * info.height;
  } catch (_) {
    return null;
  }
}

(Uint8List, Uint8List) _processImage(Uint8List input) => _guarded(() {
  final main = _upright(_decode(input), _maxEdge);
  return (
    Uint8List.fromList(img.encodeJpg(main, quality: 85)),
    _thumbnail(main),
  );
});

Uint8List _thumbnailOfImage(Uint8List input) =>
    _guarded(() => _thumbnail(_upright(_decode(input), _thumbEdge)));

T _guarded<T>(T Function() run) {
  try {
    return run();
  } on _CorruptImage {
    rethrow;
  } catch (_) {
    throw const _CorruptImage();
  }
}

img.Image _decode(Uint8List input) {
  final decoder = img.findDecoderForData(input);
  final info = decoder?.startDecode(input);
  if (decoder == null ||
      info == null ||
      info.width * info.height > maxImagePixels) {
    throw const _CorruptImage();
  }
  return decoder.decode(input) ?? (throw const _CorruptImage());
}

img.Image _upright(img.Image decoded, int edge) {
  // Shrink first: rotating or flattening a full-size decode copies it again.
  var image = img.bakeOrientation(_fit(decoded, edge));
  image.exif.clear();
  if (image.hasAlpha) image = _onWhite(image);
  return image;
}

Uint8List? _thumbnailOf(Uint8List png) {
  final image = img.decodeImage(png);
  if (image == null) return null;
  return _thumbnail(image.hasAlpha ? _onWhite(image) : image);
}

Uint8List _thumbnail(img.Image image) =>
    Uint8List.fromList(img.encodeJpg(_fit(image, _thumbEdge), quality: 80));

img.Image _onWhite(img.Image image) {
  final base = img.Image(width: image.width, height: image.height);
  img.fill(base, color: img.ColorRgb8(255, 255, 255));
  return img.compositeImage(base, image);
}

img.Image _fit(img.Image image, int edge) {
  final longest = image.width > image.height ? image.width : image.height;
  if (longest <= edge) return image;
  return image.width >= image.height
      ? img.copyResize(image, width: edge)
      : img.copyResize(image, height: edge);
}
