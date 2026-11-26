import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../providers.dart';

class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  AppLifecycleListener? _waiting;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _unlockWhenBack());
  }

  @override
  void dispose() {
    _waiting?.dispose();
    super.dispose();
  }

  /// Locked on the way out, this screen is first drawn while the app is
  /// still coming back; the system prompt needs it fully in the foreground.
  void _unlockWhenBack() {
    final now = WidgetsBinding.instance.lifecycleState;
    if (now == null || now == AppLifecycleState.resumed) {
      _unlock();
      return;
    }
    _waiting = AppLifecycleListener(
      onResume: () {
        _waiting?.dispose();
        _waiting = null;
        _unlock();
      },
    );
  }

  Future<void> _unlock() async {
    if (!mounted) return;
    final reason = AppLocalizations.of(context).lockAuthReasonUnlock;
    await ref.read(lockControllerProvider.notifier).unlock(reason);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(Space.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: Icon(
                  AppIcons.lock,
                  size: 56,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: Space.lg),
              Semantics(
                header: true,
                namesRoute: true,
                child: Text(
                  l.lockScreenTitle,
                  style: theme.textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: Space.xl),
              FilledButton(onPressed: _unlock, child: Text(l.lockUnlock)),
            ],
          ),
        ),
      ),
    );
  }
}
