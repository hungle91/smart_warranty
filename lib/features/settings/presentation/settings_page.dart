import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/phosphor_icons.dart';

import '../../../app/l10n/app_localizations.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.settingsTitle)),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(AppIcons.squaresFour),
            title: Text(l.categoriesAndRooms),
            trailing: const Icon(AppIcons.caretRight),
            onTap: () => context.push('/settings/categories-rooms'),
          ),
        ],
      ),
    );
  }
}
