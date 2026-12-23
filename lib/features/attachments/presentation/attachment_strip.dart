import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/entitlements/feature_gate.dart';
import '../../../core/entitlements/providers.dart';
import '../../../core/widgets/paywall_card.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../application/attachment_gate.dart';
import '../application/attachment_strip_controller.dart';
import '../domain/attachment.dart';
import '../domain/attachment_picker.dart';
import '../../scan/presentation/capture_source.dart';
import '../../scan/providers.dart';
import '../providers.dart';
import 'attachment_labels.dart';
import '../../../core/widgets/app_sheet.dart';

const _tileSize = 64.0;

class AttachmentStrip extends ConsumerWidget {
  const AttachmentStrip({super.key, required this.itemId});

  final String? itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(attachmentStripProvider(itemId));
    final id = itemId;
    final existing = id == null
        ? const <Attachment>[]
        : ref.watch(itemAttachmentsProvider(id)).value ?? const <Attachment>[];
    final controller = ref.read(attachmentStripProvider(itemId).notifier);

    return Semantics(
      container: true,
      label: l.attachStripLabel,
      child: SizedBox(
        height: _tileSize + Space.sm,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            for (final a in existing)
              if (!state.removedIds.contains(a.id))
                _Tile(
                  key: ValueKey('existing-${a.id}'),
                  kind: a.kind,
                  fileName: a.fileName,
                  onRemove: () => controller.removeExisting(a.id),
                  child: ExistingAttachmentThumb(attachment: a),
                ),
            for (final s in state.staged)
              _Tile(
                key: ValueKey('staged-${s.id}'),
                kind: s.kind,
                fileName: s.fileName,
                onRemove: () => controller.removeStaged(s.id),
                child: _Thumb(bytes: s.thumbnail, isPdf: s.isPdf),
              ),
            for (var i = 0; i < state.pending; i++) const _Skeleton(),
            _AddButton(
              label: l.attachAddPhoto,
              onPressed: () => _add(context, ref, AttachmentKind.photo),
            ),
            _AddButton(
              label: l.attachAddReceipt,
              onPressed: () => _add(context, ref, AttachmentKind.receipt),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _add(
    BuildContext context,
    WidgetRef ref,
    AttachmentKind initial,
  ) async {
    final choice = await showAddAttachmentSheet(context, initial);
    if (choice == null || !context.mounted) return;
    final state = ref.read(attachmentStripProvider(itemId));
    final id = itemId;
    final saved = id == null
        ? const <Attachment>[]
        : ref.read(itemAttachmentsProvider(id)).value ?? const <Attachment>[];
    final gate = checkAttach(ref.read(entitlementProvider), [
      for (final a in saved)
        if (!state.removedIds.contains(a.id)) a.kind,
      for (final s in state.staged) s.kind,
      for (var i = 0; i < state.pending; i++) AttachmentKind.photo,
    ], choice.$1);
    if (gate is Blocked && !await openPaywall(context, gate.reason)) return;
    if (!context.mounted) return;
    final source = await resolveAttachmentSource(
      context,
      ref.read(cameraPermissionGateProvider),
      choice.$2,
    );
    if (source == null || !context.mounted) return;
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final failure = await ref
        .read(attachmentStripProvider(itemId).notifier)
        .add(source, choice.$1);
    if (failure != null) {
      showAppSnackBar(messenger, attachmentErrorText(l, failure));
    }
  }
}

Future<(AttachmentKind, PickSource)?> showAddAttachmentSheet(
  BuildContext context,
  AttachmentKind initial,
) => showAppSheet<(AttachmentKind, PickSource)>(
  context: context,
  title: AppLocalizations.of(context).attachSheetTitle,
  builder: (_) => _AddSheet(initial: initial),
);

class _Tile extends StatelessWidget {
  const _Tile({
    super.key,
    required this.kind,
    required this.fileName,
    required this.onRemove,
    required this.child,
  });

  final AttachmentKind kind;
  final String fileName;
  final VoidCallback onRemove;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final label = attachmentKindLabel(l, kind);
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: Space.sm),
      child: Semantics(
        label: '$label, $fileName',
        child: SizedBox(
          width: _tileSize,
          height: _tileSize,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(Radii.md),
                child: ExcludeSemantics(child: child),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface.withValues(alpha: 0.85),
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(Radii.md),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Space.xs,
                      vertical: 2,
                    ),
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall,
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                top: 0,
                end: 0,
                child: PopupMenuButton<void>(
                  tooltip: l.menuActionsFor(fileName),
                  padding: EdgeInsets.zero,
                  style: IconButton.styleFrom(
                    minimumSize: const Size.square(48),
                    tapTargetSize: MaterialTapTargetSize.padded,
                  ),
                  // A solid disc keeps the button visible on any photo.
                  icon: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface.withValues(alpha: 0.85),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(AppIcons.dotsThreeVertical, size: 20),
                  ),
                  itemBuilder: (_) => [
                    PopupMenuItem<void>(
                      onTap: onRemove,
                      child: Text(l.attachRemove),
                    ),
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

class ExistingAttachmentThumb extends ConsumerWidget {
  const ExistingAttachmentThumb({super.key, required this.attachment});

  final Attachment attachment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bytes = ref.watch(attachmentThumbnailProvider(attachment.id)).value;
    return _Thumb(bytes: bytes, isPdf: attachment.isPdf);
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.bytes, required this.isPdf});

  final Uint8List? bytes;
  final bool isPdf;

  @override
  Widget build(BuildContext context) {
    final b = bytes;
    if (b != null) {
      return Image.memory(b, fit: BoxFit.cover, gaplessPlayback: true);
    }
    return ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Center(child: Icon(isPdf ? AppIcons.filePdf : AppIcons.image)),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: Space.sm),
      child: Semantics(
        label: l.attachProcessing,
        child: SizedBox(
          width: _tileSize,
          height: _tileSize,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(Radii.md),
            ),
            child: const Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: Space.sm),
      child: Semantics(
        button: true,
        label: label,
        onTap: onPressed,
        child: ExcludeSemantics(
          child: InkWell(
            borderRadius: BorderRadius.circular(Radii.md),
            onTap: onPressed,
            child: CustomPaint(
              foregroundPainter: _DashedBorder(scheme.outline),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: _tileSize),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Center(
                    widthFactor: 1,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(AppIcons.plus, size: 16, color: scheme.primary),
                        const SizedBox(width: Space.xs),
                        Text(
                          label,
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(color: scheme.primary),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(Radii.md),
        ),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 6) {
        canvas.drawPath(m.extractPath(d, d + 3), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}

class _AddSheet extends StatefulWidget {
  const _AddSheet({required this.initial});

  final AttachmentKind initial;

  @override
  State<_AddSheet> createState() => _AddSheetState();
}

class _AddSheetState extends State<_AddSheet> {
  late AttachmentKind _kind = widget.initial;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AttachmentKindChips(
            selected: _kind,
            onSelected: (k) => setState(() => _kind = k),
          ),
          for (final (icon, text, source) in [
            (AppIcons.camera, l.attachSourceCamera, PickSource.camera),
            (AppIcons.image, l.attachSourceGallery, PickSource.gallery),
            (AppIcons.filePdf, l.attachSourcePdf, PickSource.pdf),
          ])
            ListTile(
              leading: Icon(icon),
              title: Text(text),
              onTap: () => Navigator.pop(context, (_kind, source)),
            ),
        ],
      ),
    );
  }
}

/// The file types a user can give a new file.
class AttachmentKindChips extends StatelessWidget {
  const AttachmentKindChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  static const _kinds = [
    AttachmentKind.photo,
    AttachmentKind.receipt,
    AttachmentKind.warrantyCard,
    AttachmentKind.manual,
  ];

  final AttachmentKind selected;
  final ValueChanged<AttachmentKind> onSelected;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.lg),
          child: Text(
            l.attachKindHeading,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(Space.lg),
          child: Wrap(
            spacing: Space.sm,
            children: [
              for (final k in _kinds)
                ChoiceChip(
                  label: Text(attachmentKindLabel(l, k)),
                  selected: selected == k,
                  onSelected: (_) => onSelected(k),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Stages the files that came with a scanned receipt in the form's strip.
Future<void> attachMore(
  BuildContext context,
  WidgetRef ref,
  String? itemId,
  List<InputReader> files,
) async {
  if (files.isEmpty) return;
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final (:failed, :failure) = await ref
      .read(attachmentStripProvider(itemId).notifier)
      .addMore(files, AttachmentKind.receipt);
  if (failure != null) {
    showSavedSnackBar(messenger, [
      l.sharedLeftOut(failed),
      attachmentErrorText(l, failure),
    ]);
  }
}
