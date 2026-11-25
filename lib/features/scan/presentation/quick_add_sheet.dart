import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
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

final _log = Logger('QuickAdd');

Future<void> showQuickAdd(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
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
    final source = await showModalBottomSheet<PickSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(AppIcons.image),
              title: Text(l.quickAddPickPhoto),
              onTap: () => Navigator.of(context).pop(PickSource.gallery),
            ),
            ListTile(
              leading: const Icon(AppIcons.filePdf),
              title: Text(l.quickAddPickPdf),
              onTap: () => Navigator.of(context).pop(PickSource.pdf),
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
    final left = ref.watch(ocrFreeLeftProvider).value;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          Space.lg,
          0,
          Space.lg,
          Space.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.quickAddTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: Space.md),
            _Tile(
              icon: AppIcons.receipt,
              title: l.quickAddScanReceipt,
              subtitle: l.quickAddScanReceiptHint,
              note: switch (left) {
                null => null,
                0 => l.quickAddOcrNone,
                final n => l.quickAddOcrLeft(n),
              },
              badge: left == 0,
              recommended: true,
              onTap: () => _once(_scan),
            ),
            const SizedBox(height: Space.sm),
            _Tile(
              icon: AppIcons.barcode,
              title: l.quickAddScanCode,
              subtitle: l.quickAddScanCodeHint,
              onTap: () => _once(_scanCode),
            ),
            const SizedBox(height: Space.sm),
            _Tile(
              icon: AppIcons.pencilSimple,
              title: l.quickAddManual,
              onTap: _manual,
            ),
            const SizedBox(height: Space.sm),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () => _once(_chooseExisting),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l.quickAddPickExisting),
                    const SizedBox(width: Space.xs),
                    const Icon(AppIcons.caretRight, size: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.note,
    this.badge = false,
    this.recommended = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? note;
  final bool badge;
  final bool recommended;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        side: BorderSide(
          color: recommended ? scheme.primary : scheme.outlineVariant,
          width: recommended ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.md),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(Space.lg),
          child: Row(
            children: [
              Icon(icon, color: scheme.primary),
              const SizedBox(width: Space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    if (subtitle != null)
                      Text(subtitle!, style: theme.textTheme.bodyMedium),
                    if (note != null)
                      Text(note!, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              if (badge) const ProBadge(),
            ],
          ),
        ),
      ),
    );
  }
}
