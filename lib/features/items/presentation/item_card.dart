import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/comfort.dart';
import '../../../app/theme/motion.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../core/utils/money_format.dart';
import '../../taxonomy/domain/default_classifiers.dart';
import '../../taxonomy/presentation/classifier_display.dart';
import '../../warranty/domain/remaining_time.dart';
import '../../warranty/domain/warranty_status.dart';
import '../../warranty/presentation/remaining_text.dart';
import '../../warranty/presentation/status_badge.dart';
import '../../warranty/presentation/status_presentation.dart';
import '../domain/item.dart';

String itemHeroTag(String id) => 'item-hero-$id';

enum ItemAction { edit, delete }

class ItemCard extends StatelessWidget {
  const ItemCard({
    super.key,
    required this.item,
    required this.roomName,
    required this.categoryIconKey,
    required this.info,
    required this.locale,
    required this.onTap,
    required this.onAction,
    this.hero = true,
  });

  final Item item;
  final String? roomName;
  final String? categoryIconKey;
  final WarrantyInfo info;
  final String locale;
  final VoidCallback onTap;
  final ValueChanged<ItemAction> onAction;

  /// Off for a second card of the same item on one page: Hero tags must be unique.
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final brand = item.brand;
    final comfort = isComfort(context);
    final parts = [if (brand != null && brand.isNotEmpty) brand, ?roomName];
    final price = item.price;
    final priceText = price == null
        ? null
        : formatPrice(price.minor, price.currency, locale);
    final stacked = MediaQuery.textScalerOf(context).scale(1) >= 1.5;
    final remaining = remainingText(l, remainingTimeOf(info));
    final statusLabel = statusPresentation(l, info.status).label;
    final label = [
      item.name,
      if (!comfort) ...parts,
      statusLabel,
      remaining,
    ].join(', ');

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              label: label,
              onTap: onTap,
              excludeSemantics: true,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      motionHero(
                        context,
                        tag: hero ? itemHeroTag(item.id) : null,
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            classifierIcon(
                              categoryIconKey ?? customCategoryIconKey,
                            ),
                            color: theme.colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium,
                            ),
                            if (!comfort && parts.isNotEmpty)
                              Text(
                                parts.join(' · '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium,
                              ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                StatusBadge(status: info.status),
                                Text(
                                  remaining,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                            if (stacked && priceText != null)
                              Text(
                                priceText,
                                style: theme.textTheme.labelLarge,
                              ),
                          ],
                        ),
                      ),
                      if (!stacked && priceText != null) ...[
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            priceText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelLarge,
                          ),
                        ),
                      ],
                      const Icon(AppIcons.caretRight),
                    ],
                  ),
                ),
              ),
            ),
          ),
          PopupMenuButton<ItemAction>(
            tooltip: l.itemMenuTooltip,
            icon: const Icon(AppIcons.dotsThreeVertical),
            onSelected: onAction,
            itemBuilder: (_) => [
              PopupMenuItem(value: ItemAction.edit, child: Text(l.actionEdit)),
              PopupMenuItem(
                value: ItemAction.delete,
                child: Text(l.actionDelete),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
