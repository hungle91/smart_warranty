import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/comfort.dart';
import '../../items/domain/item.dart';
import '../../items/presentation/item_card.dart';
import '../../warranty/domain/warranty_status.dart';

class ComfortPreview extends StatelessWidget {
  const ComfortPreview({super.key, required this.comfort});

  final bool comfort;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final media = MediaQuery.of(context);
    // The app already scales by Comfort View; start from the system scale.
    final system = isComfort(context)
        ? MediaQueryData.fromView(View.of(context)).textScaler
        : media.textScaler;
    final local = buildTheme(Theme.of(context).brightness, comfort: comfort);
    final end = DateTime.now().add(const Duration(days: 400));
    return ExcludeSemantics(
      child: IgnorePointer(
        child: Theme(
          data: local,
          child: MediaQuery(
            data: media.copyWith(
              textScaler: comfort ? comfortTextScaler(system) : system,
            ),
            child: ItemCard(
              item: Item(
                id: 'preview',
                name: l.comfortPreviewItemName,
                brand: l.comfortPreviewBrand,
              ),
              roomName: l.comfortPreviewRoom,
              categoryIconKey: null,
              info: WarrantyInfo(
                status: WarrantyStatus.active,
                end: end,
                daysLeft: 400,
              ),
              hero: false,
              onTap: () {},
              onAction: (_) {},
            ),
          ),
        ),
      ),
    );
  }
}
