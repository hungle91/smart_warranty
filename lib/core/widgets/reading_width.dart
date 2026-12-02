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
    // Takes the side insets here, or the page would pad for a cutout that the
    // margin beside it already clears.
    child: SafeArea(
      top: false,
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      ),
    ),
  );
}
