import 'dart:io';
import 'dart:typed_data';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../../../core/files/temp_dirs.dart';
import '../application/ocr_service.dart';
import '../domain/ocr_rows.dart';
import '../domain/ocr_script.dart';

/// On-device only: the models ship inside the app and the image never leaves
/// the phone.
class MlKitOcrGateway implements OcrGateway {
  const MlKitOcrGateway();

  @override
  Future<List<String>> recognize(Uint8List image, OcrScript script) async {
    final dir = (await TempDirs.current()).ocr;
    await dir.create(recursive: true);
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

  TextRecognitionScript _scriptOf(OcrScript s) => switch (s) {
    OcrScript.latin => TextRecognitionScript.latin,
    OcrScript.chinese => TextRecognitionScript.chinese,
    OcrScript.japanese => TextRecognitionScript.japanese,
    OcrScript.korean => TextRecognitionScript.korean,
    OcrScript.devanagari => TextRecognitionScript.devanagiri,
  };
}
