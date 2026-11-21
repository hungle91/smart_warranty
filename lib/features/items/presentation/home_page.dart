import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/phosphor_icons.dart';

import '../../../app/l10n/app_localizations.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.homeTitle),
        actions: [
          IconButton(
            tooltip: l10n.settingsTitle,
            icon: const Icon(AppIcons.gear),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: Center(child: Text(l10n.homeEmpty)),
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.itemFormNewTitle,
        onPressed: () => context.push('/item/new'),
        child: const Icon(AppIcons.plus),
      ),
    );
  }
}
