import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../core/widgets/app_sheet.dart';
import '../application/home_query.dart';
import '../application/item_form_state.dart';
import '../domain/item.dart';
import '../domain/item_health.dart';

String missingInfoLabel(AppLocalizations l, MissingInfo info) => switch (info) {
  MissingInfo.warranty => l.missingWarranty,
  MissingInfo.receipt => l.missingReceipt,
  MissingInfo.photo => l.missingPhoto,
  MissingInfo.serial => l.missingSerial,
};

/// Where the item form fills in [info]. Months count from the purchase date,
/// so that one is asked for first.
ItemField missingInfoField(Item item, MissingInfo info) => switch (info) {
  MissingInfo.warranty =>
    item.purchaseDate == null
        ? ItemField.purchaseDate
        : ItemField.warrantyMonths,
  MissingInfo.receipt || MissingInfo.photo => ItemField.attachments,
  MissingInfo.serial => ItemField.serial,
};

/// The record is there because null is an answer too: show every item.
Future<({MissingInfo? missing})?> showMissingInfoPicker(
  BuildContext context, {
  required MissingInfo? selected,
}) => showAppSheet(
  context: context,
  isScrollControlled: true,
  title: AppLocalizations.of(context).missingLabel,
  builder: (_) => _MissingInfoSheet(selected: selected),
);

class _MissingInfoSheet extends ConsumerWidget {
  const _MissingInfoSheet({required this.selected});

  final MissingInfo? selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final health = ref.watch(itemHealthProvider).value;
    Widget option(MissingInfo? info, String label) {
      final checked = selected == info;
      final count = info == null ? null : health?.countOf(info);
      return ListTile(
        title: Text(count == null ? label : '$label · $count'),
        selected: checked,
        trailing: checked ? const Icon(AppIcons.check) : null,
        onTap: () => Navigator.pop(context, (missing: info)),
      );
    }

    return ListView(
      shrinkWrap: true,
      children: [
        option(null, l.filterAll),
        for (final info in MissingInfo.values)
          option(info, missingInfoLabel(l, info)),
      ],
    );
  }
}
