import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../core/legal_url.dart';
import '../../../core/providers.dart';
import '../../paywall/providers.dart';
import '../application/diagnostics.dart';
import 'settings_group.dart';
import 'version_tile.dart';

class LegalSection extends ConsumerWidget {
  const LegalSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final code = Localizations.localeOf(context).toString();
    void open(String base) =>
        ref.read(urlOpenerProvider)(Uri.parse(legalUrl(base, code)));
    final external = Icon(
      AppIcons.arrowSquareOut,
      size: 20,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return SettingsGroup(
      title: l.settingsLegalSection,
      children: [
        SettingsRow(
          icon: AppIcons.shieldCheck,
          title: l.privacyPolicyTitle,
          trailing: external,
          onTap: () => open(ref.read(privacyUrlProvider)),
        ),
        SettingsRow(
          icon: AppIcons.fileText,
          title: l.termsTitle,
          trailing: external,
          onTap: () => open(ref.read(termsUrlProvider)),
        ),
        SettingsRow(
          icon: AppIcons.scales,
          title: l.licensesTitle,
          onTap: () => showLicensePage(
            context: context,
            applicationName: l.appTitle,
            applicationVersion: ref.read(appVersionProvider).value,
          ),
        ),
        const VersionTile(),
      ],
    );
  }
}
