import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../warranty/providers.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final days = ref.watch(expiringSoonDaysProvider);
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
          ListTile(
            leading: const Icon(AppIcons.calendarBlank),
            title: Text(l.settingsExpiringTitle),
            subtitle: Text(l.daysCount(days)),
            trailing: const Icon(AppIcons.caretRight),
            onTap: () => _pickThreshold(context, ref, days),
          ),
        ],
      ),
    );
  }

  Future<void> _pickThreshold(
    BuildContext context,
    WidgetRef ref,
    int current,
  ) async {
    final l = AppLocalizations.of(context);
    final days = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.settingsExpiringTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: Space.xs),
              Text(
                l.settingsExpiringHint,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: Space.lg),
              Wrap(
                spacing: Space.sm,
                runSpacing: Space.sm,
                children: [
                  for (final n in {
                    ...ExpiringSoonDaysController.options,
                    current,
                  }.toList()..sort())
                    ChoiceChip(
                      label: Text(l.daysCount(n)),
                      selected: n == current,
                      onSelected: (_) => Navigator.pop(context, n),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (days != null && days != current) {
      await ref.read(expiringSoonDaysProvider.notifier).set(days);
    }
  }
}
