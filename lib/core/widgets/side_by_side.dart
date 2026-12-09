import 'package:material_ui/material_ui.dart';

import '../../app/theme/comfort.dart';

/// Equal-width children in a row, stacked at large text where they no longer
/// fit a phone side by side.
class SideBySide extends StatelessWidget {
  const SideBySide({super.key, required this.children, required this.gap});

  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) {
    if (textScaleAtLeast(context, comfortTextFactor)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: gap,
        children: children,
      );
    }
    return Row(
      spacing: gap,
      children: [for (final child in children) Expanded(child: child)],
    );
  }
}
