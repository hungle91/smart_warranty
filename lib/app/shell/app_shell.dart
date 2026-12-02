import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/reading_width.dart';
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
        body: ReadingWidth(child: shell),
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (i) =>
              shell.goBranch(i, initialLocation: i == shell.currentIndex),
          destinations: [
            NavigationDestination(
              icon: const Icon(AppIcons.house),
              selectedIcon: const Icon(AppIcons.houseFill),
              label: l.homeTitle,
            ),
            NavigationDestination(
              icon: _bell(l, attention, AppIcons.bell),
              selectedIcon: _bell(l, attention, AppIcons.bellFill),
              label: l.navReminders,
            ),
            NavigationDestination(
              icon: const Icon(AppIcons.chartBar),
              selectedIcon: const Icon(AppIcons.chartBarFill),
              label: l.navReports,
            ),
            NavigationDestination(
              icon: const Icon(AppIcons.gear),
              selectedIcon: const Icon(AppIcons.gearFill),
              label: l.settingsTitle,
            ),
          ],
        ),
      ),
    );
  }

  Widget _bell(AppLocalizations l, int attention, IconData icon) => Semantics(
    label: attention > 0 ? l.remBadgeLabel(attention) : null,
    child: Badge(
      isLabelVisible: attention > 0,
      label: Text('$attention'),
      child: Icon(icon),
    ),
  );
}
