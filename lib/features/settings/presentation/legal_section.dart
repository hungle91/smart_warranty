import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../core/legal_url.dart';
import '../../../core/providers.dart';
import '../../paywall/providers.dart';
import '../application/diagnostics.dart';
import 'section_header.dart';
import 'version_tile.dart';

class LegalSection extends ConsumerWidget {
  const LegalSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final code = Localizations.localeOf(context).languageCode;
    void open(String base) =>
        ref.read(urlOpenerProvider)(Uri.parse(legalUrl(base, code)));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsSectionHeader(l.settingsLegalSection),
        ListTile(
          leading: const Icon(AppIcons.shieldCheck),
          title: Text(l.privacyPolicyTitle),
          trailing: const Icon(AppIcons.arrowSquareOut),
          onTap: () => open(ref.read(privacyUrlProvider)),
        ),
        ListTile(
          leading: const Icon(AppIcons.fileText),
          title: Text(l.termsTitle),
          trailing: const Icon(AppIcons.arrowSquareOut),
          onTap: () => open(ref.read(termsUrlProvider)),
        ),
        ListTile(
          leading: const Icon(AppIcons.scales),
          title: Text(l.licensesTitle),
          trailing: const Icon(AppIcons.caretRight),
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
