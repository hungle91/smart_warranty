import 'package:material_ui/material_ui.dart';

import '../../app/theme/comfort.dart';
import '../../app/theme/spacing.dart';

/// A full-width single choice. At large text the segments stack: side by side
/// they no longer fit a phone.
class AppSegmentedButton<T> extends StatelessWidget {
  const AppSegmentedButton({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
  });

  final List<ButtonSegment<T>> segments;

  /// Null while nothing is chosen yet.
  final T? selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final stacked = textScaleAtLeast(context, comfortTextFactor);
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<T>(
        showSelectedIcon: false,
        direction: stacked ? Axis.vertical : Axis.horizontal,
        style: SegmentedButton.styleFrom(
          // The default pill clips the corners of stacked segments.
          shape: stacked
              ? RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Radii.lg),
                )
              : null,
          side: BorderSide(color: scheme.outline),
          selectedBackgroundColor: scheme.primaryContainer,
          selectedForegroundColor: scheme.onPrimaryContainer,
          foregroundColor: scheme.onSurface,
          textStyle: Theme.of(context).textTheme.labelLarge,
        ),
        segments: segments,
        emptySelectionAllowed: selected == null,
        selected: {?selected},
        onSelectionChanged: (s) => onChanged(s.first),
      ),
    );
  }
}
