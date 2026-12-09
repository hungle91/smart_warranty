import 'package:flutter/services.dart';

const _channel = MethodChannel('com.xocami.smart_warranty/window');

/// Copies [text] flagged as sensitive so Android hides the preview, and the
/// native side clears it after a minute. Falls back to a plain copy.
Future<void> copySensitive(String text) async {
  try {
    await _channel.invokeMethod<void>('copySensitive', text);
  } on Object {
    await Clipboard.setData(ClipboardData(text: text));
  }
}
