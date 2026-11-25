import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/theme/phosphor_icons.dart';
import '../../app/theme/spacing.dart';
import '../../app/theme/status_colors.dart';
import '../../core/entitlements/feature_gate.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/paywall_card.dart';
import '../../core/widgets/pro_badge.dart';
import '../items/domain/item.dart';
import '../items/domain/warranty_period.dart';
import '../items/presentation/item_card.dart';
import '../items/presentation/summary_tile.dart';
import '../warranty/domain/warranty_status.dart';
import '../warranty/presentation/status_badge.dart';

/// One card per warranty status, relative to [today].
class GalleryItemCards extends StatelessWidget {
  const GalleryItemCards({
    super.key,
    required this.today,
    required this.locale,
  });

  final DateTime today;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final day = DateTime.utc(today.year, today.month, today.day);
    final samples = <(String, String, DateTime?)>[
      (
        'sample-active',
        l.galleryItemFridge,
        day.add(const Duration(days: 730)),
      ),
      ('sample-soon', l.galleryItemWasher, day.add(const Duration(days: 12))),
      (
        'sample-expired',
        l.galleryItemMicrowave,
        day.subtract(const Duration(days: 95)),
      ),
      ('sample-none', l.galleryItemFan, null),
    ];
    return Column(
      children: [
        for (final (id, name, end) in samples)
          ItemCard(
            item: Item(
              id: id,
              name: name,
              brand: 'LG',
              warranty: end == null ? null : WarrantyUntil(end),
            ),
            roomName: l.galleryRoom,
            categoryIconKey: null,
            info: warrantyInfoOf(end, day),
            locale: locale,
            hero: false,
            onTap: () {},
            onAction: (_) {},
          ),
      ],
    );
  }
}

class GalleryBadges extends StatelessWidget {
  const GalleryBadges({super.key});

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: Space.sm,
    runSpacing: Space.sm,
    children: [
      for (final status in WarrantyStatus.values) StatusBadge(status: status),
    ],
  );
}

class GallerySummaryTiles extends StatelessWidget {
  const GallerySummaryTiles({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.extension<StatusColors>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SummaryTile(
          child: Text(l.tileItems(12), style: theme.textTheme.titleMedium),
        ),
        const SizedBox(height: Space.sm),
        SummaryTile(
          child: Row(
            children: [
              Icon(
                AppIcons.warningCircle,
                size: 18,
                color: colors.expiringSoon.fg,
              ),
              const SizedBox(width: Space.xs),
              Text(l.tileExpiringSoon(3), style: theme.textTheme.titleSmall),
            ],
          ),
        ),
        const SizedBox(height: Space.sm),
        SummaryTile(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.tileValueLabel, style: theme.textTheme.bodySmall),
              Text('48,5 tr ₫', style: theme.textTheme.titleMedium),
            ],
          ),
        ),
      ],
    );
  }
}

class DesignGalleryPage extends StatelessWidget {
  const DesignGalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    Widget section(String title, Widget child) => Padding(
      padding: const EdgeInsets.only(bottom: Space.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: theme.textTheme.titleSmall),
          ),
          const SizedBox(height: Space.sm),
          child,
        ],
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l.galleryTitle)),
      body: ListView(
        padding: const EdgeInsets.all(Space.lg),
        children: [
          section(
            'ItemCard',
            GalleryItemCards(today: DateTime.now(), locale: locale),
          ),
          section('StatusBadge', const GalleryBadges()),
          section('SummaryTile', const GallerySummaryTiles()),
          section('ProBadge', const ProBadge()),
          section(
            'PaywallCard',
            PaywallCard(
              reason: BlockReason.itemsLimit,
              title: l.galleryPaywallTitle,
              body: l.galleryPaywallBody,
            ),
          ),
          section(
            'Buttons',
            Wrap(
              spacing: Space.sm,
              runSpacing: Space.sm,
              children: [
                FilledButton(
                  onPressed: () {},
                  child: Text(l.galleryButtonSave),
                ),
                FilledButton.tonal(
                  onPressed: () {},
                  child: Text(l.galleryButtonTonal),
                ),
                OutlinedButton(
                  onPressed: () {},
                  child: Text(l.galleryButtonCancel),
                ),
                TextButton(onPressed: () {}, child: Text(l.galleryButtonText)),
              ],
            ),
          ),
          section(
            'EmptyState',
            SizedBox(
              height: 280,
              child: EmptyState(
                icon: AppIcons.shieldCheck,
                title: l.galleryEmptyTitle,
                description: l.galleryEmptyBody,
                action: FilledButton(
                  onPressed: () {},
                  child: Text(l.galleryEmptyAction),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
