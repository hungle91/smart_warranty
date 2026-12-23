import 'package:material_ui/material_ui.dart';

/// Replaces any snack bar on screen. With an [action] it stays 5 s: Flutter
/// would otherwise keep it until dismissed.
ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showAppSnackBar(
  ScaffoldMessengerState messenger,
  String text, {
  SnackBarAction? action,
}) {
  messenger.clearSnackBars();
  return messenger.showSnackBar(
    SnackBar(
      content: Text(text),
      duration: action == null
          ? const Duration(milliseconds: 4000)
          : const Duration(seconds: 5),
      persist: false,
      action: action,
    ),
  );
}

ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showSavedSnackBar(
  ScaffoldMessengerState messenger,
  List<String?> lines, {
  SnackBarAction? action,
}) => showAppSnackBar(messenger, lines.nonNulls.join('\n'), action: action);
