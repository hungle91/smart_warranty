import 'package:material_ui/material_ui.dart';

ButtonStyle destructiveButtonStyle(ColorScheme scheme) =>
    FilledButton.styleFrom(
      backgroundColor: scheme.error,
      foregroundColor: scheme.onError,
    );

/// Label of a delete entry in a popup menu.
class DestructiveMenuLabel extends StatelessWidget {
  const DestructiveMenuLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: TextStyle(color: Theme.of(context).colorScheme.error));
}
