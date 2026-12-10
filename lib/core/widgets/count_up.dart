import 'package:material_ui/material_ui.dart';

import '../../app/theme/motion.dart';

const _tabular = TextStyle(fontFeatures: [FontFeature.tabularFigures()]);

/// A whole number that counts up from 0 once, when first shown (design 4.4).
/// A later [value] shows at once, and so does every value with Reduce motion
/// on. TalkBack reads only the final value. Money passes minor units and
/// formats them in [format].
class CountUp extends StatefulWidget {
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
  State<CountUp> createState() => _CountUpState();
}

class _CountUpState extends State<CountUp> {
  bool _done = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) _done = true;
  }

  @override
  void didUpdateWidget(CountUp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) _done = true;
  }

  Text _text(int v) =>
      Text(widget.format(v), style: widget.style?.merge(_tabular) ?? _tabular);

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.format(widget.value),
    excludeSemantics: true,
    child: _done
        ? _text(widget.value)
        : TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: widget.value.toDouble()),
            duration: motionDuration(context, Motion.page),
            curve: Motion.curve,
            onEnd: () => setState(() => _done = true),
            builder: (_, v, _) => _text(v.round()),
          ),
  );
}
