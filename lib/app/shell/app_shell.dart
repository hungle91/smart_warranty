import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/reminders/providers.dart';
import '../l10n/app_localizations.dart';
import '../theme/phosphor_icons.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final attention = ref.watch(reminderBadgeProvider);
    return PopScope(
      canPop: shell.currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) shell.goBranch(0);
      },
      child: Scaffold(
        body: shell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (i) =>
              shell.goBranch(i, initialLocation: i == shell.currentIndex),
          destinations: [
            NavigationDestination(
              icon: const Icon(AppIcons.house),
              label: l.homeTitle,
            ),
            NavigationDestination(
              icon: Semantics(
                label: attention > 0 ? l.remBadgeLabel(attention) : null,
                child: Badge(
                  isLabelVisible: attention > 0,
                  label: Text('$attention'),
                  child: const Icon(AppIcons.bell),
                ),
              ),
              label: l.navReminders,
            ),
            NavigationDestination(
              icon: const Icon(AppIcons.chartBar),
              label: l.navReports,
            ),
            NavigationDestination(
              icon: const Icon(AppIcons.gear),
              label: l.settingsTitle,
            ),
          ],
        ),
      ),
    );
  }
}

class TitledPlaceholderPage extends StatelessWidget {
  const TitledPlaceholderPage({super.key, required this.title});

  final String Function(AppLocalizations l) title;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title(AppLocalizations.of(context)))),
  );
}
