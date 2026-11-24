import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/scan/domain/ocr_script.dart';
import 'package:smart_warranty/features/scan/domain/receipt_locales.dart';

void main() {
  const expected = {
    'zh': OcrScript.chinese,
    'zh_TW': OcrScript.chinese,
    'ja': OcrScript.japanese,
    'ko': OcrScript.korean,
    'hi': OcrScript.devanagari,
  };

  test('every NFR-07 locale maps to the script of its receipts', () {
    for (final locale in receiptLocales) {
      expect(
        ocrScriptFor(locale),
        expected[locale] ?? OcrScript.latin,
        reason: locale,
      );
    }
  });

  test('ru, ar and th fall back to Latin: ML Kit has no script for them', () {
    for (final locale in ['ru', 'ar', 'th']) {
      expect(ocrScriptFor(locale), OcrScript.latin, reason: locale);
    }
  });

  test('a region or unknown locale resolves by language code', () {
    expect(ocrScriptFor('zh_CN'), OcrScript.chinese);
    expect(ocrScriptFor('ja_JP'), OcrScript.japanese);
    expect(ocrScriptFor('xx'), OcrScript.latin);
  });
}
