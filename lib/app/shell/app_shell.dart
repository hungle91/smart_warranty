import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/reading_width.dart';
import '../../features/reminders/providers.dart';
import '../l10n/app_localizations.dart';
import '../theme/motion.dart';
import '../theme/phosphor_icons.dart';
import '../theme/spacing.dart';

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
        // Scroll views run under the floating bar; they pad their end with
        // withBottomInset.
        extendBody: true,
        body: Builder(
          builder: (context) {
            final media = MediaQuery.of(context);
            // extendBody reports the bar as padding only; a Scaffold in a tab
            // places its FAB by the view padding.
            return MediaQuery(
              data: media.copyWith(
                viewPadding: media.viewPadding.copyWith(
                  bottom: media.padding.bottom,
                ),
              ),
              child: ReadingWidth(child: shell),
            );
          },
        ),
        bottomNavigationBar: _FloatingBar(
          child: NavigationBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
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

/// The pill the [NavigationBar] sits in: 16 dp from the sides, and from the
/// bottom unless the system navigation needs more.
class _FloatingBar extends StatelessWidget {
  const _FloatingBar({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bar = theme.navigationBarTheme;
    final systemInset = MediaQuery.viewPaddingOf(context).bottom;
    return SafeArea(
      top: false,
      bottom: false,
      minimum: const EdgeInsets.symmetric(horizontal: Space.lg),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: math.max(Space.lg, systemInset + Space.sm),
        ),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: ReadingWidth.maxWidth),
            child: Material(
              color: bar.backgroundColor,
              elevation: bar.elevation ?? 0,
              shadowColor: bar.shadowColor,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Radii.bar),
                side: theme.brightness == Brightness.dark
                    ? BorderSide(color: theme.colorScheme.outlineVariant)
                    : BorderSide.none,
              ),
              clipBehavior: Clip.antiAlias,
              // The margin above already clears the system navigation.
              child: MediaQuery.removePadding(
                context: context,
                removeBottom: true,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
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
