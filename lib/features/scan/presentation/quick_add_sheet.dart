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
import '../../attachments/domain/attachment_picker.dart';
import '../../attachments/presentation/attachment_labels.dart';
import '../../entitlements/providers.dart';
import '../application/camera_permission_gate.dart';
import '../providers.dart';
import 'capture_source.dart';
import 'code_camera.dart';
import '../../../core/widgets/app_sheet.dart';

final _log = Logger('QuickAdd');

Future<void> showQuickAdd(BuildContext context) => showAppSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.xl)),
  ),
  builder: (_) => const _QuickAddSheet(),
);

class _QuickAddSheet extends ConsumerStatefulWidget {
  const _QuickAddSheet();

  @override
  ConsumerState<_QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends ConsumerState<_QuickAddSheet> {
  CameraPermissionGate get _gate => ref.read(cameraPermissionGateProvider);
  var _busy = false;

  /// A second tap while a flow runs would stack dialogs or open two cameras.
  Future<void> _once(Future<void> Function() flow) async {
    if (_busy) return;
    _busy = true;
    try {
      await flow();
    } finally {
      _busy = false;
    }
  }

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

  Future<void> _scanCode() async {
    final router = GoRouter.of(context);
    final ok = await ensureCodeCamera(context, _gate);
    if (!ok || !mounted) return;
    Navigator.of(context).pop();
    router.push('/item/scan-code');
  }

  Future<void> _chooseExisting() async {
    final l = AppLocalizations.of(context);
    final ocr = await _scanGate() is Allowed;
    if (!mounted) return;
    final source = await showAppSheet<PickSource>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(AppIcons.image),
              title: Text(l.quickAddPickPhoto),
              onTap: () => Navigator.of(sheet).pop(PickSource.gallery),
            ),
            ListTile(
              leading: const Icon(AppIcons.filePdf),
              title: Text(l.quickAddPickPdf),
              onTap: () => Navigator.of(sheet).pop(PickSource.pdf),
            ),
          ],
        ),
      ),
    );
    if (source != null && mounted) await _pick(source, ocr: ocr);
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
        messenger.showSnackBar(
          SnackBar(content: Text(attachmentErrorText(l, failure))),
        );
      case Ok(value: null):
        break;
      case Ok():
        if (mounted) navigator.pop();
        router.push(ocr ? '/item/scan-review' : '/item/new?source=scan');
    }
  }

  void _manual() {
    if (_busy) return;
    _busy = true;
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.push('/item/new');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final left = ref.watch(ocrFreeLeftProvider).value;
    final large = _largeText(context);
    final scanCode = _Tile(
      icon: AppIcons.barcode,
      title: l.quickAddScanCode,
      subtitle: l.quickAddScanCodeHint,
      onTap: () => _once(_scanCode),
    );
    final manual = _Tile(
      icon: AppIcons.pencilSimple,
      title: l.quickAddManual,
      subtitle: l.quickAddManualHint,
      onTap: _manual,
    );
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.lg),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l.quickAddTitle,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: scheme.onSurfaceVariant,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l.actionClose),
                ),
              ],
            ),
          ),
          const SizedBox(height: Space.md),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsetsDirectional.fromSTEB(
                Space.lg,
                0,
                Space.lg,
                Space.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ScanReceiptTile(left: left, onTap: () => _once(_scan)),
                  const SizedBox(height: Space.md),
                  if (large) ...[
                    scanCode,
                    const SizedBox(height: Space.md),
                    manual,
                  ] else
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: scanCode),
                          const SizedBox(width: Space.md),
                          Expanded(child: manual),
                        ],
                      ),
                    ),
                  const SizedBox(height: Space.sm),
                  Center(
                    child: TextButton(
                      onPressed: () => _once(_chooseExisting),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(child: Text(l.quickAddPickExisting)),
                          const SizedBox(width: Space.xs),
                          const Icon(AppIcons.caretRight, size: 16),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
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
  const _ScanReceiptTile({required this.left, required this.onTap});

  /// Free scans left this month; null for Premium.
  final int? left;
  final VoidCallback onTap;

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
            borderRadius: BorderRadius.circular(Radii.sm),
          ),
          child: Text(
            l.quickAddOcrBadge(n),
            style: text.labelMedium?.copyWith(color: scheme.secondary),
          ),
        ),
      ),
    };
    return Material(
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
                child: Icon(AppIcons.scan, color: scheme.onPrimary),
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
                    if (left == 0) Text(l.quickAddOcrNone, style: onContainer),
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
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Radii.lg),
      side: BorderSide(color: scheme.outline),
    );
    return Material(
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
                Icon(icon, color: scheme.primary),
                const SizedBox(height: Space.sm),
                Text(title, style: theme.textTheme.titleMedium),
                const SizedBox(height: Space.sm),
                Text(
                  subtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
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
