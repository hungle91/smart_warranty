import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/motion.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/entitlements/providers.dart';
import '../../../core/widgets/press_scale.dart';
import '../../../core/widgets/pro_badge.dart';
import '../../../core/widgets/themed_svg.dart';
import '../providers.dart';
import 'quick_setup.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _controller = PageController();
  var _page = 0;
  var _openingSweep = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(int page) => _controller.animateToPage(
    page,
    duration: motionDuration(context, Motion.page),
    curve: Motion.curve,
  );

  Future<void> _finish() =>
      ref.read(onboardingDoneProvider.notifier).complete();

  Future<void> _finishWithSweep() async {
    if (_openingSweep) return;
    _openingSweep = true;
    final router = GoRouter.of(context);
    await _finish();
    // Finishing sends the router Home; the page opens on top of that.
    await WidgetsBinding.instance.endOfFrame;
    router.push('/item/sweep');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final steps = [
      (
        'assets/illustrations/onboarding_receipts.svg',
        l.onboardingStep1Title,
        l.onboardingStep1Body,
        AppIcons.lock,
        l.onboardingStep1Note,
      ),
      (
        'assets/illustrations/onboarding_reminders.svg',
        l.onboardingStep2Title,
        l.onboardingStep2Body,
        AppIcons.clock,
        l.onboardingStep2Note,
      ),
      (
        'assets/illustrations/onboarding_privacy.svg',
        l.onboardingStep3Title,
        l.onboardingStep3Body,
        AppIcons.shield,
        l.onboardingStep3Note,
      ),
    ];
    final free = ref.watch(entitlementProvider) == Entitlement.free;
    final onSetup = _page == steps.length;
    final (noteIcon, note) = onSetup
        ? (AppIcons.gear, l.quickSetupNote)
        : (steps[_page].$4, steps[_page].$5);
    return PopScope(
      canPop: _page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _go(_page - 1);
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              Space.xl,
              Space.lg,
              Space.xl,
              Space.xxl,
            ),
            child: Column(
              children: [
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: onSetup
                      ? const SizedBox(height: 48)
                      : TextButton(
                          onPressed: _finish,
                          child: Text(l.onboardingSkip),
                        ),
                ),
                Expanded(
                  child: PageView(
                    controller: _controller,
                    onPageChanged: (i) => setState(() => _page = i),
                    children: [
                      for (final (asset, title, body, _, _) in steps)
                        _Step(asset: asset, title: title, body: body),
                      const QuickSetup(),
                    ],
                  ),
                ),
                if (!onSetup)
                  _Dots(
                    count: steps.length,
                    current: _page,
                    label: l.onboardingPageOf(_page + 1, steps.length),
                  )
                else
                  const SizedBox(height: Space.lg),
                SizedBox(
                  width: double.infinity,
                  child: PressScale(
                    child: FilledButton(
                      style: primaryActionStyle,
                      onPressed: onSetup ? _finish : () => _go(_page + 1),
                      child: Text(
                        onSetup ? l.onboardingStart : l.onboardingContinue,
                      ),
                    ),
                  ),
                ),
                if (onSetup) ...[
                  TextButton(
                    onPressed: _finishWithSweep,
                    child: Text(l.sweepTitle),
                  ),
                  TextButton(
                    onPressed: () => context.push('/restore'),
                    child: Text(l.restoreBackupAction),
                  ),
                ],
                const SizedBox(height: Space.lg),
                _Note(
                  icon: noteIcon,
                  text: note,
                  badge: _page == 2 && free ? const ProBadge() : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({
    required this.count,
    required this.current,
    required this.label,
  });

  final int count;
  final int current;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final duration = motionDuration(context, Motion.fast);
    return Semantics(
      label: label,
      liveRegion: true,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.xl),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < count; i++)
              AnimatedContainer(
                duration: duration,
                curve: Motion.fastCurve,
                width: i == current ? Space.xl : Space.sm,
                height: Space.sm,
                margin: const EdgeInsets.symmetric(horizontal: Space.xs),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(Radii.sm / 2),
                  color: i == current ? scheme.primary : scheme.outlineVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.text, this.badge});

  final IconData icon;
  final String text;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 16, color: color),
          ),
        ),
        const SizedBox(width: Space.sm),
        Flexible(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(color: color),
          ),
        ),
        if (badge != null) ...[const SizedBox(width: Space.sm), badge!],
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.asset, required this.title, required this.body});

  final String asset;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: ThemedSvg(asset),
                  ),
                ),
              ),
              Semantics(
                header: true,
                namesRoute: true,
                child: Text(title, style: theme.textTheme.headlineSmall),
              ),
              const SizedBox(height: Space.md),
              Text(
                body,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
