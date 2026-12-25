import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';

/// "Repair or replace?": [percent] of the price has gone into repairs.
class RepairShareNotice extends StatelessWidget {
  const RepairShareNotice(this.percent, {super.key});

  final int percent;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final share = NumberFormat.percentPattern(
      Localizations.localeOf(context).toString(),
    ).format(percent / 100);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(AppIcons.warning),
            const SizedBox(width: Space.md),
            Expanded(child: Text(l.ownershipRepairShare(share))),
          ],
        ),
      ),
    );
  }
}
