import 'settings_store.dart';
import 'utils/clock.dart';

typedef ErrorStamp = ({DateTime at, String type});

/// Keeps only the time and the error type, shown on the Diagnostics page:
/// messages and stacks can hold file paths or item names.
Future<void> recordErrorStamp(
  SettingsStore store,
  String key,
  Object error, {
  Clock clock = DateTime.now,
}) async {
  try {
    await store.write(
      key,
      '${clock().millisecondsSinceEpoch}|${error.runtimeType}',
    );
  } on Object {
    // Called from the error handlers, so a failed write must not raise again.
  }
}

ErrorStamp? parseErrorStamp(String? raw) {
  if (raw == null) return null;
  final cut = raw.indexOf('|');
  final millis = int.tryParse(cut < 0 ? raw : raw.substring(0, cut));
  if (cut < 0 || millis == null) return null;
  return (
    at: DateTime.fromMillisecondsSinceEpoch(millis),
    type: raw.substring(cut + 1),
  );
}
