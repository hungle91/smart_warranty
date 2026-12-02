import 'package:material_ui/material_ui.dart';

/// Keeps a form or reading page at the design's maximum content width (design
/// section 4.3), centered over the page background.
class ReadingWidth extends StatelessWidget {
  const ReadingWidth({super.key, required this.child});

  static const maxWidth = 720.0;

  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Theme.of(context).scaffoldBackgroundColor,
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    ),
  );
}
