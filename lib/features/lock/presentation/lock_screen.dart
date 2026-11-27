import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../providers.dart';
import 'lock_badge.dart';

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
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            // Scrolls only when large text no longer fits the screen.
            child: CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Space.xl,
                      vertical: Space.xxl,
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const LockBadge(),
                              const SizedBox(height: Space.lg),
                              Semantics(
                                header: true,
                                namesRoute: true,
                                child: Text(
                                  l.lockScreenTitle,
                                  style: theme.textTheme.headlineSmall,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              const SizedBox(height: Space.lg),
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 280,
                                ),
                                child: Text(
                                  l.lockScreenBody,
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: Space.xl),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(56),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(Radii.lg),
                              ),
                            ),
                            icon: const Icon(AppIcons.fingerprint, size: 20),
                            label: Text(l.lockUnlock),
                            onPressed: _unlock,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
