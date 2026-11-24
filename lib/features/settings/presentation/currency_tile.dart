import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../core/default_currency.dart';
import 'currency_picker.dart';

class CurrencyTile extends ConsumerWidget {
  const CurrencyTile({super.key, this.hint});

  /// Shown under the title; the current code then moves to the trailing side.
  final String? hint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final currency = ref.watch(defaultCurrencyProvider);
    return ListTile(
      leading: const Icon(AppIcons.currencyCircleDollar),
      title: Text(l.settingsCurrencyTitle),
      subtitle: Text(hint ?? currency),
      trailing: hint == null
          ? const Icon(AppIcons.caretRight)
          : Text(currency, style: Theme.of(context).textTheme.titleMedium),
      onTap: () async {
        final code = await showCurrencyPicker(context, currency);
        if (code != null) {
          await ref.read(defaultCurrencyProvider.notifier).set(code);
        }
      },
    );
  }
}
