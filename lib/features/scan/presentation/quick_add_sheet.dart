import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/utils/result.dart';
import '../../attachments/domain/attachment_picker.dart';
import '../../attachments/presentation/attachment_labels.dart';
import '../application/camera_permission_gate.dart';
import '../providers.dart';
import 'camera_primer.dart';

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

  Future<void> _scan() async {
    final access = await _gate.check();
    if (!mounted) return;
    switch (access) {
      case CameraAccess.granted:
        if (!mounted) return;
        final action = await showCameraPrimer(context, CameraPrimer.tip);
        if (action == CameraPrimerAction.openCamera) {
          await _pick(PickSource.camera);
        }
      case CameraAccess.askFirst:
        if (!mounted) return;
        final action = await showCameraPrimer(context, CameraPrimer.askFirst);
        switch (action) {
          case CameraPrimerAction.allow:
            await _request();
          case CameraPrimerAction.choosePhoto:
            await _pick(PickSource.gallery);
          default:
        }
      case CameraAccess.blocked:
        await _blocked();
    }
  }

  Future<void> _request() async {
    final result = await _gate.request();
    if (!mounted) return;
    switch (result) {
      case CameraRequestResult.granted:
        await _pick(PickSource.camera);
      case CameraRequestResult.denied:
        final action = await showCameraPrimer(context, CameraPrimer.denied);
        if (action == CameraPrimerAction.choosePhoto) {
          await _pick(PickSource.gallery);
        }
      case CameraRequestResult.blocked:
        await _blocked();
    }
  }

  Future<void> _blocked() async {
    if (!mounted) return;
    final action = await showCameraPrimer(context, CameraPrimer.blocked);
    switch (action) {
      case CameraPrimerAction.openSettings:
        await _gate.openSettings();
      case CameraPrimerAction.choosePhoto:
        await _pick(PickSource.gallery);
      default:
    }
  }

  Future<void> _chooseExisting() async {
    final l = AppLocalizations.of(context);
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
    if (source != null && mounted) await _pick(source);
  }

  /// Picks first and navigates only with a result, so cancelling keeps the
  /// sheet open.
  Future<void> _pick(PickSource source) async {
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
        router.push('/item/new?source=scan');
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
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.lg),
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
              recommended: true,
              onTap: () => _once(_scan),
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
    this.recommended = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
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
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
