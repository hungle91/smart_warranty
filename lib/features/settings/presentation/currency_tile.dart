import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../core/default_currency.dart';
import '../../../core/widgets/currency_picker.dart';
import 'settings_group.dart';

class CurrencyTile extends ConsumerWidget {
  const CurrencyTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final currency = ref.watch(defaultCurrencyProvider);
    return SettingsRow(
      icon: AppIcons.currencyCircleDollar,
      title: l.settingsCurrencyTitle,
      value: currency,
      onTap: () async {
        final code = await showCurrencyPicker(context, currency);
        if (code != null) {
          await ref.read(defaultCurrencyProvider.notifier).set(code);
        }
      },
    );
  }
}
