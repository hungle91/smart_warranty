import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../providers.dart';
import 'lock_badge.dart';
import 'lock_screen.dart';
import 'screen_lock_dialog.dart';

/// Hides the whole app behind the lock screen. The app stays built (and so
/// keeps its place) but is neither painted nor reachable while locked.
class LockGate extends ConsumerStatefulWidget {
  const LockGate({super.key, required this.navigatorKey, required this.child});

  /// The app's navigator, which sits below this gate and shows its notices.
  final GlobalKey<NavigatorState> navigatorKey;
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

  // Registered before the router's own observer (this gate is its ancestor),
  // so Back never reaches the navigator hidden behind the lock screen.
  @override
  Future<bool> didPopRoute() async {
    if (!ref.read(lockControllerProvider).locked) return false;
    await SystemNavigator.pop();
    return true;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) =>
      ref.read(lockControllerProvider.notifier).onLifecycle(state);

  @override
  Widget build(BuildContext context) {
    final locked = ref.watch(lockControllerProvider.select((s) => s.locked));
    final covered = ref.watch(lockControllerProvider.select((s) => s.covered));
    ref.listen(lockControllerProvider.select((s) => s.locked), (_, now) {
      if (now) FocusManager.instance.primaryFocus?.unfocus();
    });
    ref.listen(lockControllerProvider.select((s) => s.turnedOffNoScreenLock), (
      _,
      now,
    ) {
      if (!now) return;
      WidgetsBinding.instance.addPostFrameCallback((_) => _explainTurnedOff());
    });
    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(
          offstage: locked,
          child: ExcludeSemantics(excluding: covered, child: widget.child),
        ),
        if (locked) const LockScreen(),
        if (covered && !locked) const _PrivacyCover(),
      ],
    );
  }

  void _explainTurnedOff() {
    final context = widget.navigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    ref.read(lockControllerProvider.notifier).clearTurnedOffNotice();
    final l = AppLocalizations.of(context);
    showScreenLockDialog(
      context,
      ref,
      title: l.lockTurnedOffTitle,
      body: l.lockTurnedOffBody,
    );
  }
}

/// Hides the app while it leaves the screen; nothing to read or tap.
class _PrivacyCover extends StatelessWidget {
  const _PrivacyCover();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ColoredBox(
      key: const Key('privacy-cover'),
      color: scheme.surface,
      child: const Center(child: LockBadge()),
    );
  }
}
