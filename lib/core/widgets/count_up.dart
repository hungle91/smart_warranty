import 'package:material_ui/material_ui.dart';

import '../../app/theme/motion.dart';

const _tabular = TextStyle(fontFeatures: [FontFeature.tabularFigures()]);

/// A whole number that counts up from 0 when first shown, then from the shown
/// number to each new [value] (design 4.4). With Reduce motion every value shows
/// at once. TalkBack reads only the final value. Money passes minor units and
/// formats them in [format].
class CountUp extends StatelessWidget {
  const CountUp({
    super.key,
    required this.value,
    required this.format,
    this.style,
  });

  final int value;
  final String Function(int) format;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Semantics(
    label: format(value),
    excludeSemantics: true,
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: reduceMotion(context) ? Duration.zero : Motion.page,
      curve: Motion.curve,
      builder: (_, v, _) =>
          Text(format(v.round()), style: style?.merge(_tabular) ?? _tabular),
    ),
  );
}
