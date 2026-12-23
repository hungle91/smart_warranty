import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/comfort.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/utils/result.dart';
import '../../../core/widgets/paywall_card.dart';
import '../../../core/widgets/pro_badge.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../../attachments/domain/attachment_picker.dart';
import '../../attachments/presentation/attachment_labels.dart';
import '../../entitlements/providers.dart';
import '../application/camera_permission_gate.dart';
import '../providers.dart';
import 'capture_source.dart';
import '../../../core/widgets/app_sheet.dart';

final _log = Logger('QuickAdd');

Future<void> showQuickAdd(BuildContext context) => showAppSheet<void>(
  context: context,
  isScrollControlled: true,
  title: AppLocalizations.of(context).quickAddTitle,
  builder: (_) => const _QuickAddSheet(),
);

class _QuickAddSheet extends ConsumerStatefulWidget {
  const _QuickAddSheet();

  @override
  ConsumerState<_QuickAddSheet> createState() => _QuickAddSheetState();
}

enum _Flow { scan, photo, pdf, leave }

class _QuickAddSheetState extends ConsumerState<_QuickAddSheet> {
  CameraPermissionGate get _gate => ref.read(cameraPermissionGateProvider);
  _Flow? _running;

  bool get _busy => _running != null;

  /// A second tap while a flow runs would stack dialogs or open two cameras.
  Future<void> _once(_Flow flow, Future<void> Function() run) async {
    if (_busy) return;
    setState(() => _running = flow);
    try {
      await run();
    } finally {
      if (mounted) setState(() => _running = null);
    }
  }

  VoidCallback? _tap(_Flow flow, Future<void> Function() run) =>
      _busy ? null : () => _once(flow, run);

  /// Fails open: a broken counter must not stop a scan.
  Future<GateResult> _scanGate() async {
    try {
      return await ref.read(featureGateProvider)(const ScanReceipt());
    } on Object catch (e) {
      _log.warning('scan gate failed, allowing the scan', e);
      return const Allowed();
    }
  }

  Future<void> _scan() async {
    final gate = await _scanGate();
    if (!mounted) return;
    if (gate is Blocked && !await openPaywall(context, gate.reason)) return;
    if (!mounted) return;
    final source = await chooseCaptureSource(context, _gate);
    if (source != null && mounted) await _pick(source);
  }

  Future<void> _chooseExisting(PickSource source) async {
    final ocr = await _scanGate() is Allowed;
    if (!mounted) return;
    await _pick(source, ocr: ocr);
  }

  /// Picks first and navigates only with a result, so cancelling keeps the
  /// sheet open. Without [ocr] the file goes straight to the form as a receipt.
  Future<void> _pick(PickSource source, {bool ocr = true}) async {
    if (!mounted) return;
    final router = GoRouter.of(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final l = AppLocalizations.of(context);
    final picked = await ref.read(pickReceiptProvider)(source);
    switch (picked) {
      case Err(:final failure):
        if (mounted) navigator.pop();
        showAppSnackBar(messenger, attachmentErrorText(l, failure));
      case Ok(value: null):
        break;
      case Ok():
        if (mounted) navigator.pop();
        router.push(ocr ? '/item/scan-review' : '/item/new?source=scan');
    }
  }

  void _open(String path) {
    if (_busy) return;
    _running = _Flow.leave;
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.push(path);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final left = ref.watch(ocrFreeLeftProvider).value;
    final large = _largeText(context);
    final noOcr = left == 0 ? l.quickAddPickNoOcr : null;
    final photo = _Tile(
      icon: AppIcons.image,
      title: l.quickAddPickPhoto,
      subtitle: noOcr,
      busy: _running == _Flow.photo,
      onTap: _tap(_Flow.photo, () => _chooseExisting(PickSource.gallery)),
    );
    final pdf = _Tile(
      icon: AppIcons.filePdf,
      title: l.quickAddPickPdf,
      subtitle: noOcr,
      busy: _running == _Flow.pdf,
      onTap: _tap(_Flow.pdf, () => _chooseExisting(PickSource.pdf)),
    );
    final manual = _Tile(
      icon: AppIcons.pencilSimple,
      title: l.quickAddManual,
      subtitle: l.quickAddManualHint,
      onTap: _busy ? null : () => _open('/item/new'),
    );
    final sweep = _Tile(
      icon: AppIcons.house,
      title: l.sweepTitle,
      subtitle: l.sweepHint,
      onTap: _busy ? null : () => _open('/item/sweep'),
    );
    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.fromSTEB(
        Space.lg,
        Space.sm,
        Space.lg,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ScanReceiptTile(
            left: left,
            busy: _running == _Flow.scan,
            onTap: _tap(_Flow.scan, _scan),
          ),
          const SizedBox(height: Space.md),
          if (large) ...[
            photo,
            const SizedBox(height: Space.md),
            pdf,
          ] else
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: photo),
                  const SizedBox(width: Space.md),
                  Expanded(child: pdf),
                ],
              ),
            ),
          const SizedBox(height: Space.md),
          manual,
          const SizedBox(height: Space.md),
          sweep,
        ],
      ),
    );
  }
}

/// From 130% text the side-by-side tiles and the trailing badge run out of
/// width, so they stack.
bool _largeText(BuildContext context) => textScaleAtLeast(context, 1.3);

/// The recommended way in (design 04), with the free scans left.
class _ScanReceiptTile extends StatelessWidget {
  const _ScanReceiptTile({
    required this.left,
    required this.busy,
    required this.onTap,
  });

  /// Free scans left this month; null for Premium.
  final int? left;
  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = theme.textTheme;
    final onContainer = text.bodyMedium?.copyWith(
      color: scheme.onPrimaryContainer,
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Radii.lg),
      side: BorderSide(color: scheme.primary, width: 2),
    );
    final large = _largeText(context);
    final badge = switch (left) {
      null => null,
      0 => const ProBadge(),
      final n => Semantics(
        label: l.quickAddOcrLeft(n),
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.sm,
            vertical: Space.xs,
          ),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(Radii.full),
          ),
          child: Text(
            l.quickAddOcrBadge(n),
            style: text.labelMedium?.copyWith(color: scheme.secondary),
          ),
        ),
      ),
    };
    return _Dimmed(
      dim: onTap == null && !busy,
      child: Material(
        color: scheme.primaryContainer,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(Space.lg),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(Radii.md),
                  ),
                  child: busy
                      ? _Spinner(color: scheme.onPrimary)
                      : Icon(AppIcons.scan, color: scheme.onPrimary),
                ),
                const SizedBox(width: Space.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.quickAddScanReceipt,
                        style: text.titleMedium?.copyWith(
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      Text(l.quickAddScanReceiptHint, style: onContainer),
                      Text(l.receiptTip, style: onContainer),
                      if (left == 0)
                        Text(l.quickAddOcrNone, style: onContainer),
                      if (large && badge != null) ...[
                        const SizedBox(height: Space.xs),
                        badge,
                      ],
                    ],
                  ),
                ),
                if (!large && badge != null) ...[
                  const SizedBox(width: Space.sm),
                  badge,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.busy = false,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Radii.lg),
      side: BorderSide(color: scheme.outline),
    );
    return _Dimmed(
      dim: onTap == null && !busy,
      child: Material(
        color: scheme.surfaceContainerLowest,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 96),
            child: Padding(
              padding: const EdgeInsets.all(Space.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  busy
                      ? _Spinner(color: scheme.primary)
                      : Icon(icon, color: scheme.primary),
                  const SizedBox(height: Space.sm),
                  Text(title, style: theme.textTheme.titleMedium),
                  if (subtitle case final text?) ...[
                    const SizedBox(height: Space.sm),
                    Text(
                      text,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Same footprint as an icon, so the tile does not change size while it runs.
class _Spinner extends StatelessWidget {
  const _Spinner({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    label: AppLocalizations.of(context).actionProcessing,
    child: ExcludeSemantics(
      child: SizedBox.square(
        dimension: 24,
        child: CircularProgressIndicator(strokeWidth: 3, color: color),
      ),
    ),
  );
}

class _Dimmed extends StatelessWidget {
  const _Dimmed({required this.dim, required this.child});

  final bool dim;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      dim ? Opacity(opacity: 0.5, child: child) : child;
}
