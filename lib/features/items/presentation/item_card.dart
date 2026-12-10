import 'dart:typed_data';

import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/comfort.dart';
import '../../../app/theme/motion.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../taxonomy/domain/default_classifiers.dart';
import '../../taxonomy/presentation/classifier_display.dart';
import '../../warranty/domain/remaining_time.dart';
import '../../warranty/domain/warranty_status.dart';
import '../../warranty/presentation/remaining_text.dart';
import '../../warranty/presentation/status_badge.dart';
import '../../warranty/presentation/status_presentation.dart';
import '../domain/item.dart';
import '../../../core/widgets/app_sheet.dart';

String itemHeroTag(String id) => 'item-hero-$id';

enum ItemAction { edit, delete }

/// Edit and delete sit behind a long press (and TalkBack custom actions);
/// the detail page has them too (design 03-home).
class ItemCard extends StatelessWidget {
  const ItemCard({
    super.key,
    required this.item,
    required this.roomName,
    required this.categoryIconKey,
    required this.info,
    required this.onTap,
    required this.onAction,
    this.hero = true,
    this.thumbnail,
  });

  final Item item;
  final String? roomName;
  final String? categoryIconKey;
  final WarrantyInfo info;
  final VoidCallback onTap;
  final ValueChanged<ItemAction> onAction;

  /// Off for a second card of the same item on one page: Hero tags must be unique.
  final bool hero;

  /// The product photo; the category icon stands in when there is none.
  final Uint8List? thumbnail;

  Future<void> _showActions(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final action = await showAppSheet<ItemAction>(
      context: context,
      title: item.name,
      builder: (sheet) => ListView(
        shrinkWrap: true,
        children: [
          ListTile(
            leading: const Icon(AppIcons.pencilSimple),
            title: Text(l.actionEdit),
            onTap: () => Navigator.pop(sheet, ItemAction.edit),
          ),
          ListTile(
            iconColor: Theme.of(sheet).colorScheme.error,
            textColor: Theme.of(sheet).colorScheme.error,
            leading: const Icon(AppIcons.trash),
            title: Text(l.actionDelete),
            onTap: () => Navigator.pop(sheet, ItemAction.delete),
          ),
        ],
      ),
    );
    if (action != null) onAction(action);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brand = item.brand;
    final comfort = isComfort(context);
    // Comfort View drops the brand but keeps the room, which is what tells
    // two items of one name apart.
    final parts = [
      if (!comfort && brand != null && brand.isNotEmpty) brand,
      ?roomName,
    ];
    final nameLines = textScaleAtLeast(context, comfortTextFactor) ? 3 : 2;
    final remaining = remainingText(l, remainingTimeOf(info));
    final statusLabel = statusPresentation(l, info.status).label;
    final label = [item.name, ...parts, statusLabel, remaining].join(', ');
    final badge = StatusBadge(status: info.status, text: remaining);
    final details = parts.isEmpty
        ? null
        : Text(
            parts.join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          );

    return Card(
      margin: const EdgeInsets.symmetric(vertical: Space.xs),
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true,
        label: label,
        onTap: onTap,
        customSemanticsActions: {
          CustomSemanticsAction(label: l.actionEdit): () =>
              onAction(ItemAction.edit),
          CustomSemanticsAction(label: l.actionDelete): () =>
              onAction(ItemAction.delete),
        },
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          onLongPress: () => _showActions(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Space.md,
              // Denser than the 12 dp grid so a list shows more cards.
              vertical: 10,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                motionHero(
                  context,
                  tag: hero ? itemHeroTag(item.id) : null,
                  child: Container(
                    width: Space.xxxl,
                    height: Space.xxxl,
                    clipBehavior: Clip.antiAlias,
                    // Drawn over the photo, so a white one still has an edge.
                    // Always set: a null one drops a wrapper and would remount
                    // the switcher below.
                    foregroundDecoration: BoxDecoration(
                      border: thumbnail == null
                          ? null
                          : Border.all(color: scheme.outlineVariant),
                      borderRadius: BorderRadius.circular(Radii.md),
                    ),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(Radii.md),
                    ),
                    child: AnimatedSwitcher(
                      duration: motionDuration(context, Motion.fast),
                      child: thumbnail != null
                          ? SizedBox.expand(
                              key: const ValueKey('photo'),
                              child: Image.memory(
                                thumbnail!,
                                fit: BoxFit.cover,
                                gaplessPlayback: true,
                              ),
                            )
                          : Icon(
                              classifierIcon(
                                categoryIconKey ?? customCategoryIconKey,
                              ),
                              key: const ValueKey('icon'),
                              color: scheme.primary,
                            ),
                    ),
                  ),
                ),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        maxLines: nameLines,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: Space.xs),
                      // Brand and room drop to their own line, then get cut,
                      // before the badge loses any of the time left.
                      Wrap(
                        spacing: Space.sm,
                        runSpacing: Space.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [badge, if (!comfort) ?details],
                      ),
                      if (comfort && details != null) ...[
                        const SizedBox(height: Space.xs),
                        details,
                      ],
                    ],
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
