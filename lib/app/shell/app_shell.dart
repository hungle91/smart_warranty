import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/reading_width.dart';
import '../../features/lock/providers.dart';
import '../../features/reminders/providers.dart';
import '../l10n/app_localizations.dart';
import '../theme/motion.dart';
import '../theme/phosphor_icons.dart';
import '../theme/spacing.dart';
import 'wiggle_bell.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  /// Where the drop finds each tab's icon.
  final _iconKeys = List.generate(4, (_) => GlobalKey());

  @override
  Widget build(BuildContext context) {
    final shell = widget.shell;
    final l = AppLocalizations.of(context);
    final attention = ref.watch(reminderBadgeProvider);
    final locked = ref.watch(lockControllerProvider.select((s) => s.locked));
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
          child: _DropIndicator(
            index: shell.currentIndex,
            iconKeys: _iconKeys,
            child: NavigationBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              // The drop behind the bar stands in for the indicator.
              indicatorColor: Colors.transparent,
              selectedIndex: shell.currentIndex,
              onDestinationSelected: (i) =>
                  shell.goBranch(i, initialLocation: i == shell.currentIndex),
              destinations: [
                for (final (i, (icon, selected, label)) in [
                  (AppIcons.house, AppIcons.houseFill, l.homeTitle),
                  (AppIcons.bell, AppIcons.bellFill, l.navReminders),
                  (AppIcons.chartBar, AppIcons.chartBarFill, l.navReports),
                  (AppIcons.gear, AppIcons.gearFill, l.settingsTitle),
                ].indexed)
                  NavigationDestination(
                    icon: KeyedSubtree(
                      key: _iconKeys[i],
                      child: i == 1
                          ? _bell(
                              l,
                              Icon(i == shell.currentIndex ? selected : icon),
                              selected: i == shell.currentIndex,
                              attention: attention,
                              locked: locked,
                            )
                          : Icon(i == shell.currentIndex ? selected : icon),
                    ),
                    label: label,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _bell(
    AppLocalizations l,
    Icon bell, {
    required bool selected,
    required int attention,
    required bool locked,
  }) {
    final icon = WiggleBell(
      attention: attention,
      selected: selected,
      locked: locked,
      child: bell,
    );
    return attention == 0
        ? icon
        : Semantics(
            label: l.remBadgeLabel(attention),
            // The label above reads the real count; the capped digits would
            // repeat it.
            child: ExcludeSemantics(
              child: Badge.count(count: attention, maxCount: 99, child: icon),
            ),
          );
  }
}

/// Paints the selection behind [child], a [NavigationBar] whose own indicator
/// is transparent, as a drop that stretches to the new tab and then gathers
/// there (design 5.2). The icons are found through [iconKeys], so the drop is
/// right in either text direction and at any label height.
class _DropIndicator extends StatefulWidget {
  const _DropIndicator({
    required this.index,
    required this.iconKeys,
    required this.child,
  });

  final int index;
  final List<GlobalKey> iconKeys;
  final Widget child;

  @override
  State<_DropIndicator> createState() => _DropIndicatorState();
}

class _DropIndicatorState extends State<_DropIndicator>
    with SingleTickerProviderStateMixin {
  static const _lead = Interval(0, 0.65, curve: Motion.curve);
  static const _trail = Interval(0.35, 1, curve: Motion.curve);

  final _paintKey = GlobalKey();
  late final _move = AnimationController(vsync: this, value: 1);

  /// The ends of the drop when the move began, as positions between tabs.
  late (double, double) _from = _rest(widget.index);
  var _reduced = false;

  static (double, double) _rest(int index) =>
      (index.toDouble(), index.toDouble());

  (double, double) _endsTowards(int index) {
    if (_reduced) return _rest(index);
    final to = index.toDouble();
    final (start, end) = _from;
    final ahead = to >= end;
    double at(double from, Interval pace) =>
        from + (to - from) * pace.transform(_move.value);
    return (at(start, ahead ? _trail : _lead), at(end, ahead ? _lead : _trail));
  }

  @override
  void didUpdateWidget(_DropIndicator old) {
    super.didUpdateWidget(old);
    if (old.index == widget.index) return;
    _from = _endsTowards(old.index);
    _reduced = reduceMotion(context);
    _move
      ..duration = motionDuration(context, Motion.page)
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _move.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    key: const ValueKey('nav-drop'),
    painter: _DropPainter(
      repaint: _move,
      // primaryContainer is one step from the bar's own color and would not
      // show.
      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.16),
      ends: () => _endsTowards(widget.index),
      // Reduce motion: no travel, the drop fades in on the new tab.
      opacity: () => _reduced ? Motion.fastCurve.transform(_move.value) : 1,
      center: _centerOf,
    ),
    child: KeyedSubtree(key: _paintKey, child: widget.child),
  );

  Offset? _centerOf(int index) {
    final origin = _paintKey.currentContext?.findRenderObject();
    final icon = widget.iconKeys[index].currentContext?.findRenderObject();
    if (origin is! RenderBox || icon is! RenderBox || !icon.hasSize) {
      return null;
    }
    return icon.localToGlobal(icon.size.center(Offset.zero), ancestor: origin);
  }
}

class _DropPainter extends CustomPainter {
  const _DropPainter({
    required Listenable repaint,
    required this.color,
    required this.ends,
    required this.opacity,
    required this.center,
  }) : super(repaint: repaint);

  /// The M3 indicator.
  static const _size = Size(64, 32);

  final Color color;
  final (double, double) Function() ends;
  final double Function() opacity;
  final Offset? Function(int index) center;

  Offset? _at(double position) {
    final before = center(position.floor());
    final after = center(position.ceil());
    if (before == null || after == null) return null;
    return Offset.lerp(before, after, position - position.floor());
  }

  @override
  void paint(Canvas canvas, Size size) {
    final (start, end) = ends();
    final a = _at(start);
    final b = _at(end);
    if (a == null || b == null) return;
    final midY = (a.dy + b.dy) / 2;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(
          math.min(a.dx, b.dx) - _size.width / 2,
          midY - _size.height / 2,
          math.max(a.dx, b.dx) + _size.width / 2,
          midY + _size.height / 2,
        ),
        Radius.circular(_size.height / 2),
      ),
      Paint()..color = color.withValues(alpha: color.a * opacity()),
    );
  }

  @override
  bool shouldRepaint(_DropPainter old) => true;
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
                // Keeps the edge over a card of the same color.
                side: BorderSide(color: theme.colorScheme.outlineVariant),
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
