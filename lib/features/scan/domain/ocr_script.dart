enum OcrScript { latin, chinese, japanese, korean, devanagari }

/// ML Kit ships no Cyrillic, Arabic or Thai recognizer, so those locales read
/// with Latin and rely on digits, currency codes and brand names.
OcrScript ocrScriptFor(String locale) {
  final language = locale.split(RegExp('[_-]')).first;
  return switch (language) {
    'zh' => OcrScript.chinese,
    'ja' => OcrScript.japanese,
    'ko' => OcrScript.korean,
    'hi' => OcrScript.devanagari,
    _ => OcrScript.latin,
  };
}
