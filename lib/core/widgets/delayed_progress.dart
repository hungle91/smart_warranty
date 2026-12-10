import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app/theme/motion.dart';

/// A centered spinner for data read from the local DB. Those reads usually
/// finish within a few frames, so the spinner appears only after
/// [Motion.loadingDelay] instead of flashing.
class DelayedProgress extends StatefulWidget {
  const DelayedProgress({super.key});

  @override
  State<DelayedProgress> createState() => _DelayedProgressState();
}

class _DelayedProgressState extends State<DelayedProgress> {
  late final Timer _timer;
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(Motion.loadingDelay, () {
      if (mounted) setState(() => _shown = true);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    opacity: _shown ? 1 : 0,
    duration: motionDuration(context, Motion.fast),
    curve: Motion.fastCurve,
    child: _shown
        ? const SafeArea(
            top: false,
            child: Center(child: CircularProgressIndicator()),
          )
        : const SizedBox.expand(),
  );
}
