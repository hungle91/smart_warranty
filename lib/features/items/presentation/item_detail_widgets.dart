import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/motion.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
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
  });

  final String itemId;
  final Attachment? photo;
  final String? categoryIconKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final a = photo;
    final image = a == null ? null : ref.watch(attachmentBytesProvider(a.id));
    final bytes = image?.value;
    final showIcon =
        bytes == null && (a == null || (image != null && !image.isLoading));
    final placeholder = ColoredBox(
      color: showIcon
          ? theme.colorScheme.primaryContainer
          : theme.colorScheme.surfaceContainerHighest,
      child: showIcon
          ? Center(
              child: Icon(
                classifierIcon(categoryIconKey ?? customCategoryIconKey),
                size: 64,
                color: theme.colorScheme.primary,
              ),
            )
          : null,
    );
    return motionHero(
      context,
      tag: itemHeroTag(itemId),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Radii.xl),
        // A photo, or one still loading, keeps 16:9 so the page does not jump.
        child: showIcon
            ? SizedBox(height: 140, width: double.infinity, child: placeholder)
            : AspectRatio(
                aspectRatio: 16 / 9,
                child: bytes != null
                    ? Image.memory(
                        bytes,
                        fit: BoxFit.cover,
                        gaplessPlayback: true,
                      )
                    : placeholder,
              ),
      ),
    );
  }
}

class DetailSectionTitle extends StatelessWidget {
  const DetailSectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Space.xl, bottom: Space.sm),
    child: Row(
      children: [
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.titleMedium),
        ),
        ?trailing,
      ],
    ),
  );
}

/// The purchase and product facts in one card, rows split by dividers (design 07).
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
    // The slack absorbs Android reporting 130% as the float 1.2999999.
    final stacked =
        MediaQuery.textScalerOf(context).scale(1) + 0.01 >=
        (extra.isEmpty ? 1.5 : 1.3);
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

/// Half-width tonal button under the warranty card (design 07).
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
        minimumSize: const Size.fromHeight(52),
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(Radii.lg)),
        ),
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
  const AddFileTile({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = AppLocalizations.of(context).attachSheetTitle;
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
