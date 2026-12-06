import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../application/diagnostics.dart';
import 'settings_group.dart';
import 'version_tile.dart';

class LegalSection extends ConsumerWidget {
  const LegalSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return SettingsGroup(
      title: l.settingsLegalSection,
      children: [
        SettingsRow(
          icon: AppIcons.shieldCheck,
          title: l.privacyPolicyTitle,
          onTap: () => context.push('/legal/privacy'),
        ),
        SettingsRow(
          icon: AppIcons.fileText,
          title: l.termsTitle,
          onTap: () => context.push('/legal/terms'),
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
