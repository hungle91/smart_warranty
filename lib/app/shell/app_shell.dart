import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/reading_width.dart';
import '../../features/reminders/providers.dart';
import '../l10n/app_localizations.dart';
import '../theme/motion.dart';
import '../theme/phosphor_icons.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final attention = ref.watch(reminderBadgeProvider);
    return PopScope(
      canPop: shell.currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) shell.goBranch(0);
      },
      child: Scaffold(
        body: ReadingWidth(child: shell),
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (i) =>
              shell.goBranch(i, initialLocation: i == shell.currentIndex),
          destinations: [
            NavigationDestination(
              icon: const Icon(AppIcons.house),
              selectedIcon: const Icon(AppIcons.houseFill),
              label: l.homeTitle,
            ),
            NavigationDestination(
              icon: _bell(l, attention, AppIcons.bell),
              selectedIcon: _bell(l, attention, AppIcons.bellFill),
              label: l.navReminders,
            ),
            NavigationDestination(
              icon: const Icon(AppIcons.chartBar),
              selectedIcon: const Icon(AppIcons.chartBarFill),
              label: l.navReports,
            ),
            NavigationDestination(
              icon: const Icon(AppIcons.gear),
              selectedIcon: const Icon(AppIcons.gearFill),
              label: l.settingsTitle,
            ),
          ],
        ),
      ),
    );
  }

  Widget _bell(AppLocalizations l, int attention, IconData icon) => Semantics(
    label: attention > 0 ? l.remBadgeLabel(attention) : null,
    // The label above reads the real count; the capped digits would repeat it.
    child: ExcludeSemantics(
      child: Badge.count(
        count: attention,
        maxCount: 99,
        isLabelVisible: attention > 0,
        child: Icon(icon),
      ),
    ),
  );
}

/// The branch navigators of the shell, kept alive like
/// `StatefulShellRoute.indexedStack` does; a newly picked tab fades in
/// (design 4.4).
class FadingBranches extends StatefulWidget {
  const FadingBranches({
    super.key,
    required this.index,
    required this.children,
  });

  final int index;
  final List<Widget> children;

  @override
  State<FadingBranches> createState() => _FadingBranchesState();
}

class _FadingBranchesState extends State<FadingBranches>
    with SingleTickerProviderStateMixin {
  late final _fade = AnimationController(vsync: this, value: 1);
  late final _opacity = CurvedAnimation(parent: _fade, curve: Motion.curve);

  @override
  void didUpdateWidget(FadingBranches old) {
    super.didUpdateWidget(old);
    if (old.index == widget.index) return;
    _fade.duration = motionDuration(context, Motion.base);
    _opacity.curve = reduceMotion(context) ? Motion.fastCurve : Motion.curve;
    _fade.forward(from: 0);
  }

  @override
  void dispose() {
    _opacity.dispose();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IndexedStack(
    index: widget.index,
    children: [
      for (final (i, child) in widget.children.indexed)
        Offstage(
          offstage: i != widget.index,
          // Same tree for every branch so switching never remounts one.
          child: FadeTransition(
            opacity: i == widget.index ? _opacity : kAlwaysCompleteAnimation,
            child: TickerMode(enabled: i == widget.index, child: child),
          ),
        ),
    ],
  );
}
