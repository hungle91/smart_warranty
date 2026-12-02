import 'package:material_ui/material_ui.dart';

void showSavedSnackBar(
  ScaffoldMessengerState messenger,
  List<String?> lines, {
  SnackBarAction? action,
}) {
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(lines.nonNulls.join('\n')),
        duration: const Duration(seconds: 5),
        persist: false,
        action: action,
      ),
    );
}
