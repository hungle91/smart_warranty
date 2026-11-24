import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/default_currency.dart';
import '../../settings/presentation/comfort_preview.dart';
import '../../settings/presentation/currency_picker.dart';
import '../../settings/providers.dart';

class QuickSetup extends ConsumerWidget {
  const QuickSetup({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final currency = ref.watch(defaultCurrencyProvider);
    final comfort = ref.watch(
      appearanceSettingsProvider.select((s) => s.comfort),
    );
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: Space.lg),
      children: [
        Semantics(
          header: true,
          child: Text(l.quickSetupTitle, style: theme.textTheme.headlineSmall),
        ),
        const SizedBox(height: Space.xs),
        Text(l.quickSetupSubtitle, style: theme.textTheme.bodyLarge),
        const SizedBox(height: Space.lg),
        ListTile(
          leading: const Icon(AppIcons.currencyCircleDollar),
          title: Text(l.settingsCurrencyTitle),
          subtitle: Text(l.quickSetupCurrencyHint),
          trailing: Text(currency, style: theme.textTheme.titleMedium),
          onTap: () async {
            final code = await showCurrencyPicker(context, currency);
            if (code != null) {
              await ref.read(defaultCurrencyProvider.notifier).set(code);
            }
          },
        ),
        SwitchListTile(
          secondary: const Icon(AppIcons.eye),
          title: Text(l.settingsComfortTitle),
          subtitle: Text(l.settingsComfortHint),
          value: comfort,
          onChanged: ref.read(appearanceSettingsProvider.notifier).setComfort,
        ),
        ComfortPreview(comfort: comfort),
      ],
    );
  }
}
