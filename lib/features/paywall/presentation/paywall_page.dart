import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/comfort.dart';
import '../../../app/theme/motion.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/entitlements/providers.dart';
import '../../../core/entitlements/purchases_gateway.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/confetti_burst.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/press_scale.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../../../core/widgets/side_by_side.dart';
import '../domain/benefits.dart';
import '../domain/savings.dart';
import '../providers.dart';

class PaywallPage extends ConsumerStatefulWidget {
  const PaywallPage({super.key, this.reason});

  final BlockReason? reason;

  @override
  ConsumerState<PaywallPage> createState() => _PaywallPageState();
}

enum _Busy { none, buying, restoring }

enum _Welcome { purchased, restored }

class _PaywallPageState extends ConsumerState<PaywallPage> {
  PremiumPlan? _plan;
  var _busy = _Busy.none;

  /// Set once Premium is on: the page then welcomes and only returns true.
  _Welcome? _welcome;
  bool get _working => _busy != _Busy.none;

  PremiumPackage _selected(List<PremiumPackage> packages) =>
      packages.firstWhere(
        (p) => p.plan == _plan,
        orElse: () => packages.firstWhere(
          (p) => p.plan == PremiumPlan.yearly,
          orElse: () => packages.first,
        ),
      );

  Future<void> _buy(PremiumPlan plan) async {
    final l = AppLocalizations.of(context);
    final service = ref.read(entitlementServiceProvider);
    if (service == null) {
      showAppSnackBar(ScaffoldMessenger.of(context), l.paywallFailed);
      return;
    }
    setState(() => _busy = _Busy.buying);
    final outcome = await service.purchase(plan);
    if (!mounted) return;
    setState(() => _busy = _Busy.none);
    switch (outcome) {
      case Purchased(:final snapshot) when snapshot.isPremium:
        setState(() => _welcome = _Welcome.purchased);
      case PurchaseCancelled():
        break;
      case PurchasePending() || Purchased():
        showAppSnackBar(ScaffoldMessenger.of(context), l.paywallPending);
      case PurchaseFailed() || PurchaseAlreadyOwned():
        showAppSnackBar(ScaffoldMessenger.of(context), l.paywallFailed);
    }
  }

  Future<void> _restore() async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = _Busy.restoring);
    final result = await ref.read(restorePremiumProvider)();
    if (!mounted) return;
    setState(() => _busy = _Busy.none);
    switch (result) {
      case RestoreResult.restored:
        setState(() => _welcome = _Welcome.restored);
      case RestoreResult.none:
        showAppSnackBar(ScaffoldMessenger.of(context), l.restoreNone);
      case RestoreResult.failed:
        showAppSnackBar(ScaffoldMessenger.of(context), l.purchaseRestoreFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final welcome = _welcome;
    if (welcome != null) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) context.pop(true);
        },
        child: _WelcomeView(
          reason: widget.reason,
          confetti: welcome == _Welcome.purchased,
          onContinue: () => context.pop(true),
        ),
      );
    }
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final offerings = ref.watch(offeringsProvider);
    final packages = offerings.value;
    final chosen = packages == null ? null : _selected(packages);
    final scrollFooter = textScaleAtLeast(context, 1.3);
    final footer = Padding(
      // Inside the list, which already insets the sides.
      padding: EdgeInsets.symmetric(
        vertical: Space.lg,
        horizontal: scrollFooter ? 0 : Space.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (chosen != null) ...[
            _BuyButton(
              package: chosen,
              busy: _busy == _Busy.buying,
              disabled: _working,
              onPressed: () => _buy(chosen.plan),
            ),
            const SizedBox(height: Space.sm),
            Text(
              _terms(l, chosen),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: Space.sm),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              TextButton.icon(
                onPressed: _working ? null : _restore,
                icon: _busy == _Busy.restoring
                    ? const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : null,
                label: Text(l.paywallRestore),
              ),
              TextButton(
                onPressed: _working ? null : () => context.push('/legal/terms'),
                child: Text(l.paywallTerms),
              ),
              TextButton(
                onPressed: _working
                    ? null
                    : () => context.push('/legal/privacy'),
                child: Text(l.paywallPrivacy),
              ),
            ],
          ),
        ],
      ),
    );
    return PopScope(
      canPop: !_working,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppIconButton(
                  label: l.paywallClose,
                  icon: AppIcons.x,
                  onPressed: _working ? null : () => context.pop(false),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: Space.lg),
                  children: [
                    _Header(title: l.paywallTitle, subtitle: l.paywallSubtitle),
                    const SizedBox(height: Space.lg),
                    for (final b in benefitsFor(widget.reason))
                      _BenefitRow(text: _benefitText(l, b)),
                    const SizedBox(height: Space.lg),
                    if (offerings.isLoading)
                      Padding(
                        padding: const EdgeInsets.all(Space.xl),
                        child: Column(
                          children: [
                            const CircularProgressIndicator(),
                            const SizedBox(height: Space.md),
                            Text(l.paywallLoading, textAlign: TextAlign.center),
                          ],
                        ),
                      )
                    else if (packages == null)
                      ErrorState(
                        message: l.paywallOfferingError,
                        onRetry: () => ref.invalidate(offeringsProvider),
                      )
                    else
                      _Plans(
                        packages: packages,
                        selected: chosen!.plan,
                        busy: _working,
                        onSelect: (p) => setState(() => _plan = p),
                      ),
                    if (scrollFooter) footer,
                  ],
                ),
              ),
              if (!scrollFooter) footer,
            ],
          ),
        ),
      ),
    );
  }
}

String _benefitText(AppLocalizations l, Benefit b) => switch (b) {
  Benefit.items => l.benefitItems,
  Benefit.pdfReport => l.benefitPdf,
  Benefit.backup => l.benefitBackup,
  Benefit.appLock => l.benefitAppLock,
  Benefit.ocr => l.benefitOcr,
  Benefit.attachments => l.benefitAttachments,
  Benefit.csv => l.benefitCsv,
  Benefit.breakdown => l.benefitBreakdown,
  Benefit.maintenance => l.benefitMaintenance,
  Benefit.autoBackup => l.benefitAutoBackup,
  Benefit.ownership => l.benefitOwnership,
};

String _priceLine(AppLocalizations l, PremiumPackage p) => switch (p.plan) {
  PremiumPlan.yearly => l.pricePerYear(p.priceText),
  PremiumPlan.monthly => l.pricePerMonth(p.priceText),
  PremiumPlan.lifetime => p.priceText,
};

String _terms(AppLocalizations l, PremiumPackage p) {
  if (p.plan == PremiumPlan.lifetime) return l.paywallLifetimeTerms;
  final price = _priceLine(l, p);
  if (!p.hasTrial) return l.paywallRenewTerms(price);
  final days = p.trialDays;
  return days == null
      ? l.paywallTrialTerms(price)
      : l.paywallTrialTermsDays(days, price);
}

class _Header extends StatelessWidget {
  const _Header({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        const _Badge(),
        const SizedBox(width: Space.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                namesRoute: true,
                child: Text(title, style: theme.textTheme.headlineSmall),
              ),
              Text(subtitle, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: 32,
      backgroundColor: scheme.primaryContainer,
      child: Icon(AppIcons.shieldCheck, size: 36, color: scheme.primary),
    );
  }
}

class _WelcomeView extends StatelessWidget {
  const _WelcomeView({
    required this.reason,
    required this.confetti,
    required this.onContinue,
  });

  final BlockReason? reason;
  final bool confetti;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(Space.lg),
                    children: [
                      const SizedBox(height: Space.xl),
                      Center(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(
                            begin: reduceMotion(context) ? 1 : 0.6,
                            end: 1,
                          ),
                          duration: motionDuration(context, Motion.page),
                          curve: Motion.curve,
                          builder: (context, scale, child) =>
                              Transform.scale(scale: scale, child: child),
                          child: const _Badge(),
                        ),
                      ),
                      const SizedBox(height: Space.lg),
                      Semantics(
                        liveRegion: true,
                        header: true,
                        child: Text(
                          l.paywallWelcomeTitle,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall,
                        ),
                      ),
                      const SizedBox(height: Space.lg),
                      for (final b in benefitsFor(reason))
                        _BenefitRow(text: _benefitText(l, b)),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(Space.lg),
                  child: FilledButton(
                    style: primaryActionStyle,
                    onPressed: onContinue,
                    child: Text(l.paywallContinue),
                  ),
                ),
              ],
            ),
          ),
          if (confetti) const Positioned.fill(child: ConfettiBurst()),
        ],
      ),
    );
  }
}

class _BenefitRow extends StatelessWidget {
  const _BenefitRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Space.xs),
    child: Row(
      children: [
        Icon(AppIcons.check, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: Space.md),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
        ),
      ],
    ),
  );
}

class _Plans extends StatelessWidget {
  const _Plans({
    required this.packages,
    required this.selected,
    required this.busy,
    required this.onSelect,
  });

  final List<PremiumPackage> packages;
  final PremiumPlan selected;
  final bool busy;
  final ValueChanged<PremiumPlan> onSelect;

  @override
  Widget build(BuildContext context) {
    final yearly = packages.where((p) => p.plan == PremiumPlan.yearly);
    final others = packages.where((p) => p.plan != PremiumPlan.yearly);
    final savings = yearlySavingsPercent(packages);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final p in yearly)
          _PlanCard(
            package: p,
            selected: selected == p.plan,
            savings: savings,
            onTap: busy ? null : () => onSelect(p.plan),
          ),
        if (yearly.isNotEmpty) const SizedBox(height: Space.md),
        SideBySide(
          gap: Space.md,
          children: [
            for (final p in others)
              _PlanCard(
                package: p,
                selected: selected == p.plan,
                onTap: busy ? null : () => onSelect(p.plan),
              ),
          ],
        ),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.package,
    required this.selected,
    required this.onTap,
    this.savings,
  });

  final PremiumPackage package;
  final bool selected;
  final VoidCallback? onTap;
  final int? savings;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final name = switch (package.plan) {
      PremiumPlan.yearly => l.planYearly,
      PremiumPlan.monthly => l.planMonthly,
      PremiumPlan.lifetime => l.planLifetime,
    };
    final days = package.trialDays;
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? scheme.primaryContainer : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Radii.lg),
            side: BorderSide(
              color: selected ? scheme.primary : scheme.outline,
              width: selected ? 2 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(Radii.lg),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(Space.lg),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: theme.textTheme.labelLarge),
                        Text(
                          _priceLine(l, package),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        if (package.hasTrial)
                          Text(
                            days == null
                                ? l.paywallTrialGeneric
                                : l.paywallTrialDays(days),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (selected)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: Space.sm),
                      child: Icon(AppIcons.check, color: scheme.primary),
                    ),
                  if (savings != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Space.md,
                        vertical: Space.xs,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.primary,
                        borderRadius: BorderRadius.circular(Radii.full),
                      ),
                      child: Text(
                        l.paywallSave(savings!),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onPrimary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BuyButton extends StatefulWidget {
  const _BuyButton({
    required this.package,
    required this.busy,
    required this.disabled,
    required this.onPressed,
  });

  final PremiumPackage package;
  final bool busy;
  final bool disabled;
  final VoidCallback onPressed;

  @override
  State<_BuyButton> createState() => _BuyButtonState();
}

class _BuyButtonState extends State<_BuyButton>
    with SingleTickerProviderStateMixin {
  static final _total = Motion.page + Motion.shimmer;
  late final _shine = AnimationController(vsync: this, duration: _total);
  late final _sweep = CurvedAnimation(
    parent: _shine,
    curve: Interval(
      Motion.page.inMilliseconds / _total.inMilliseconds,
      1,
      curve: Motion.shimmerCurve,
    ),
  );
  bool _shone = false;

  void _maybeShine() {
    if (_shone || widget.busy || widget.disabled) return;
    _shone = true;
    if (!reduceMotion(context)) _shine.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _maybeShine();
  }

  @override
  void didUpdateWidget(_BuyButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _maybeShine();
  }

  @override
  void dispose() {
    _sweep.dispose();
    _shine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final _BuyButton(:package, :busy, :disabled, :onPressed) = widget;
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final days = package.trialDays;
    final label = !package.hasTrial
        ? l.paywallCtaBuy
        : days == null
        ? l.paywallCtaTrial
        : l.paywallCtaTrialDays(days);
    final button = FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: scheme.secondary,
        foregroundColor: scheme.onSecondary,
      ).merge(primaryActionStyle),
      onPressed: disabled ? null : onPressed,
      child: busy
          ? SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                semanticsLabel: l.paywallBuying,
              ),
            )
          : Text(label),
    );
    return PressScale(
      enabled: !disabled,
      child: Stack(
        children: [
          button,
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _shine,
                builder: (context, _) => _shine.isAnimating
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(Radii.lg),
                        child: CustomPaint(
                          painter: _ShinePainter(
                            _sweep.value,
                            scheme.onSecondary,
                            Directionality.of(context),
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShinePainter extends CustomPainter {
  _ShinePainter(this.progress, this.color, this.direction);

  final double progress;
  final Color color;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final band = size.width * 0.35;
    final start = -band + (size.width + band) * progress;
    final left = direction == TextDirection.rtl
        ? size.width - start - band
        : start;
    final rect = Rect.fromLTWH(left, 0, band, size.height);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          colors: [
            color.withValues(alpha: 0),
            color.withValues(alpha: 0.35),
            color.withValues(alpha: 0),
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_ShinePainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.direction != direction;
}
