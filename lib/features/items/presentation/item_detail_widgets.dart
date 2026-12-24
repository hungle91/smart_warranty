import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/comfort.dart';
import '../../../app/theme/motion.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/widgets/form_widgets.dart';
import 'item_card.dart';
import '../../attachments/domain/attachment.dart';
import '../../attachments/presentation/attachment_labels.dart';
import '../../attachments/presentation/attachment_strip.dart';
import '../../attachments/providers.dart';
import '../../taxonomy/domain/default_classifiers.dart';
import '../../taxonomy/presentation/classifier_display.dart';

class DetailHero extends ConsumerWidget {
  const DetailHero({
    super.key,
    required this.itemId,
    required this.photo,
    required this.categoryIconKey,
    required this.onAddPhoto,
    this.loading = false,
  });

  final String itemId;
  final Attachment? photo;
  final String? categoryIconKey;
  final VoidCallback onAddPhoto;

  /// The files are not listed yet, so there may still be a photo.
  final bool loading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final a = photo;
    final image = a == null ? null : ref.watch(attachmentBytesProvider(a.id));
    final bytes = image?.value;
    // Cached from the list, so the Hero flies the picture, not an empty box,
    // while the full photo is decrypted.
    final thumb = a != null && image!.isLoading
        ? ref.watch(attachmentThumbnailProvider(a.id)).value
        : null;
    final showIcon =
        bytes == null && (a == null || (image != null && !image.isLoading));
    final l = AppLocalizations.of(context);
    final icon = Icon(
      classifierIcon(categoryIconKey ?? customCategoryIconKey),
      size: a == null ? 32 : 64,
      color: theme.colorScheme.primary,
    );
    final Widget child;
    if (a == null && loading) {
      return const SizedBox(height: 80);
    }
    if (a == null) {
      // No photo: a short row that adds one, not a tall decoration.
      child = ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: 80,
          minWidth: double.infinity,
        ),
        // Scales down while the Hero flies out of a 48 dp list thumbnail.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              icon,
              const SizedBox(width: Space.md),
              Icon(AppIcons.plus, size: 16, color: theme.colorScheme.primary),
              const SizedBox(width: Space.xs),
              Text(
                l.attachAddPhoto,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
      );
    } else if (showIcon) {
      child = SizedBox(
        height: 140,
        width: double.infinity,
        child: Center(child: icon),
      );
    } else {
      // A photo, or one still loading, keeps one size so the page does not jump.
      const maxHeight = 220.0;
      final dpr = MediaQuery.devicePixelRatioOf(context);
      // One decode for both layers, sized for the largest box rather than the
      // laid-out one: during a Hero flight the size changes every frame and
      // would decode again each time. A smaller decode for the blurred layer
      // aliases thin lines into bands, so it shares this one.
      final ImageProvider? decoded = bytes != null
          ? ResizeImage(
              MemoryImage(bytes),
              width: (MediaQuery.sizeOf(context).width * dpr).round(),
              height: (maxHeight * dpr).round(),
              policy: ResizeImagePolicy.fit,
            )
          : thumb != null
          ? MemoryImage(thumb)
          : null;
      child = RepaintBoundary(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: maxHeight),
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: AnimatedSwitcher(
              duration: motionDuration(context, Motion.fast),
              child: decoded == null
                  ? const SizedBox.expand(key: ValueKey('icon'))
                  : SizedBox.expand(
                      key: const ValueKey('photo'),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          ImageFiltered(
                            imageFilter: ImageFilter.blur(
                              sigmaX: 24,
                              sigmaY: 24,
                              tileMode: TileMode.clamp,
                            ),
                            child: Image(
                              image: decoded,
                              fit: BoxFit.cover,
                              gaplessPlayback: true,
                            ),
                          ),
                          Image(
                            image: decoded,
                            fit: BoxFit.contain,
                            gaplessPlayback: true,
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      );
    }
    void open() => context.push('/attachment/${a!.id}');
    final onTap = a == null ? onAddPhoto : open;
    return motionHero(
      context,
      tag: itemHeroTag(itemId),
      child: Semantics(
        button: true,
        label: a == null
            ? l.attachAddPhoto
            : '${attachmentKindLabel(l, a.kind)}, ${a.fileName}',
        onTap: onTap,
        excludeSemantics: true,
        child: Material(
          color: showIcon
              ? theme.colorScheme.primaryContainer
              : theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(Radii.xl),
          clipBehavior: Clip.antiAlias,
          child: InkWell(onTap: onTap, child: child),
        ),
      ),
    );
  }
}

/// One group of facts under the same title and icon as its card in the item
/// form. With no rows it says so and offers [onAdd], so a sparse item shows
/// what can still be filled in.
class DetailSection extends StatelessWidget {
  const DetailSection({
    super.key,
    required this.title,
    required this.icon,
    required this.rows,
    required this.onAdd,
    this.action,
  });

  final String title;
  final IconData icon;
  final List<Widget> rows;
  final VoidCallback onAdd;

  /// A button below the rows.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return FormCard(
      title: title,
      icon: icon,
      children: [
        if (rows.isEmpty)
          // One node naming the section: three bare "Add" buttons would be
          // indistinguishable to a screen reader.
          Semantics(
            button: true,
            label: '$title: ${l.detailSectionEmpty}. ${l.detailSectionAdd}',
            onTap: onAdd,
            excludeSemantics: true,
            child: InkWell(
              borderRadius: BorderRadius.circular(Radii.md),
              onTap: onAdd,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: Space.xxxl),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l.detailSectionEmpty,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: Space.md),
                    Text(
                      l.detailSectionAdd,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, row) in rows.indexed) ...[
                if (i > 0) const Divider(height: 1),
                row,
              ],
            ],
          ),
        if (action case final action?)
          Align(alignment: AlignmentDirectional.centerStart, child: action),
      ],
    );
  }
}

/// Rows that open other screens, split by dividers.
class DetailInfoCard extends StatelessWidget {
  const DetailInfoCard({
    super.key,
    required this.rows,
    this.padding = const EdgeInsets.symmetric(
      horizontal: Space.lg,
      vertical: Space.xs,
    ),
  });

  final List<Widget> rows;

  /// Zero for rows that bring their own padding, such as list tiles.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, row) in rows.indexed) ...[
            if (i > 0) const Divider(height: 1),
            row,
          ],
        ],
      ),
    ),
  );
}

TextStyle? detailValueStyle(ThemeData theme) =>
    theme.textTheme.bodyMedium?.copyWith(
      fontWeight: FontWeight.w600,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

class DetailInfoRow extends StatelessWidget {
  DetailInfoRow({super.key, required this.label, required String value})
    : value = _ValueText(value),
      extra = const [];

  /// A row whose value comes with its own controls, such as the serial.
  const DetailInfoRow.custom({
    super.key,
    required this.label,
    required this.value,
    this.extra = const [],
  });

  final String label;
  final Widget value;

  /// Buttons after the value; they move below it from 130% text, earlier than
  /// plain rows, so they never squeeze the value onto two lines.
  final List<Widget> extra;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelText = Text(
      label,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
    final stacked = textScaleAtLeast(context, extra.isEmpty ? 1.5 : 1.3);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: Space.xxxl),
      child: DefaultTextStyle.merge(
        textAlign: stacked ? TextAlign.start : TextAlign.end,
        child: stacked
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: Space.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    labelText,
                    value,
                    if (extra.isNotEmpty) Wrap(children: extra),
                  ],
                ),
              )
            : Row(
                children: [
                  labelText,
                  const SizedBox(width: Space.lg),
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: value,
                    ),
                  ),
                  ...extra,
                ],
              ),
      ),
    );
  }
}

class _ValueText extends StatelessWidget {
  const _ValueText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: detailValueStyle(Theme.of(context)));
}

/// Tonal button under the warranty card; two share the row (design 07).
class DetailQuickAction extends StatelessWidget {
  const DetailQuickAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FilledButton.tonalIcon(
      style: FilledButton.styleFrom(
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
      ),
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      label: Text(label, maxLines: 2, overflow: TextOverflow.ellipsis),
    );
  }
}

class AttachmentGridTile extends StatelessWidget {
  const AttachmentGridTile({super.key, required this.attachment});

  final Attachment attachment;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final label = attachmentKindLabel(l, attachment.kind);
    void open() => context.push('/attachment/${attachment.id}');
    return Semantics(
      button: true,
      label: '$label, ${attachment.fileName}',
      onTap: open,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.md),
        onTap: open,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(Radii.md),
              child: ExistingAttachmentThumb(attachment: attachment),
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
          ],
        ),
      ),
    );
  }
}

/// Stands in for the empty grid so adding the first file is one tap.
class AddFileTile extends StatelessWidget {
  const AddFileTile({super.key, required this.onTap, this.label});

  final VoidCallback onTap;

  /// Defaults to "Add a file".
  final String? label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = this.label ?? AppLocalizations.of(context).attachSheetTitle;
    return Semantics(
      button: true,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.md),
          side: BorderSide(color: theme.colorScheme.outline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(AppIcons.plus, color: theme.colorScheme.primary),
              const SizedBox(height: Space.xs),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AddingTile extends StatelessWidget {
  const AddingTile({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context).attachProcessing,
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
  );
}
