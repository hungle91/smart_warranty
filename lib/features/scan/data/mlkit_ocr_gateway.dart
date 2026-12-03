import 'dart:io';
import 'dart:typed_data';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:path_provider/path_provider.dart';

import '../application/ocr_service.dart';
import '../domain/ocr_rows.dart';
import '../domain/ocr_script.dart';

/// On-device only: the models ship inside the app and the image never leaves
/// the phone.
class MlKitOcrGateway implements OcrGateway {
  const MlKitOcrGateway();

  @override
  Future<List<String>> recognize(Uint8List image, OcrScript script) async {
    final dir = await getTemporaryDirectory();
    await _sweep(dir);
    final file = File(
      '${dir.path}/ocr_${DateTime.now().microsecondsSinceEpoch}',
    );
    await file.writeAsBytes(image, flush: true);
    final recognizer = TextRecognizer(script: _scriptOf(script));
    try {
      final text = await recognizer.processImage(
        InputImage.fromFilePath(file.path),
      );
      return joinOcrRows([
        for (final block in text.blocks)
          for (final line in block.lines)
            (
              text: line.text,
              left: line.boundingBox.left,
              top: line.boundingBox.top,
              bottom: line.boundingBox.bottom,
            ),
      ]);
    } finally {
      await recognizer.close();
      if (file.existsSync()) await file.delete();
    }
  }

  /// A killed app leaves its receipt copy behind; clear old ones.
  Future<void> _sweep(Directory dir) async {
    final cutoff = DateTime.now().subtract(const Duration(minutes: 5));
    await for (final e in dir.list()) {
      if (e is File &&
          e.uri.pathSegments.last.startsWith('ocr_') &&
          e.lastModifiedSync().isBefore(cutoff)) {
        await e.delete();
      }
    }
  }

  TextRecognitionScript _scriptOf(OcrScript s) => switch (s) {
    OcrScript.latin => TextRecognitionScript.latin,
    OcrScript.chinese => TextRecognitionScript.chinese,
    OcrScript.japanese => TextRecognitionScript.japanese,
    OcrScript.korean => TextRecognitionScript.korean,
    OcrScript.devanagari => TextRecognitionScript.devanagiri,
  };
}
