import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/theme/phosphor_icons.dart';
import '../../app/theme/spacing.dart';
import '../../core/entitlements/feature_gate.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/paywall_card.dart';
import '../../core/widgets/pro_badge.dart';
import '../items/domain/item.dart';
import '../items/domain/warranty_period.dart';
import '../items/presentation/item_card.dart';
import '../warranty/domain/warranty_status.dart';
import '../warranty/presentation/status_badge.dart';
import '../warranty/presentation/warranty_ring.dart';

/// One card per warranty status, relative to [today].
class GalleryItemCards extends StatelessWidget {
  const GalleryItemCards({super.key, required this.today});

  final DateTime today;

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

class GalleryWarrantyRing extends StatelessWidget {
  const GalleryWarrantyRing({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Center(
          child: WarrantyRing(
            active: 19,
            expiringSoon: 3,
            expired: 2,
            centerText: '92%',
            caption: l.ringCaption,
            semanticsLabel: l.overviewRingSemantics(92, 22, 24, 19, 3, 2),
          ),
        ),
      ),
    );
  }
}

class DesignGalleryPage extends StatelessWidget {
  const DesignGalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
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
            'Dev tools',
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton.tonal(
                onPressed: () => context.push('/backup-folder-lab'),
                child: const Text('Backup folder lab'),
              ),
            ),
          ),
          section('ItemCard', GalleryItemCards(today: DateTime.now())),
          section('StatusBadge', const GalleryBadges()),
          section('WarrantyRing', const GalleryWarrantyRing()),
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
