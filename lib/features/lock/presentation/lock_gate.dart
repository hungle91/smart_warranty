import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers.dart';
import 'lock_screen.dart';

/// Hides the whole app behind the lock screen. The app stays built (and so
/// keeps its place) but is neither painted nor reachable while locked.
class LockGate extends ConsumerStatefulWidget {
  const LockGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<LockGate> createState() => _LockGateState();
}

class _LockGateState extends ConsumerState<LockGate>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) =>
      ref.read(lockControllerProvider.notifier).onLifecycle(state);

  @override
  Widget build(BuildContext context) {
    final locked = ref.watch(lockControllerProvider.select((s) => s.locked));
    ref.listen(lockControllerProvider.select((s) => s.locked), (_, now) {
      if (now) FocusManager.instance.primaryFocus?.unfocus();
    });
    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(offstage: locked, child: widget.child),
        if (locked) const LockScreen(),
      ],
    );
  }
}
