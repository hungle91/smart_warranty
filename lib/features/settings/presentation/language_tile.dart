import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/locale_resolver.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../providers.dart';

class LanguageTile extends ConsumerWidget {
  const LanguageTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final choice = ref.watch(localeChoiceProvider);
    return ListTile(
      leading: const Icon(AppIcons.globe),
      title: Text(l.settingsLanguageTitle),
      subtitle: Text(
        choice == null
            ? l.settingsLanguageSystem
            : languageNames[choice] ?? choice,
      ),
      trailing: const Icon(AppIcons.caretRight),
      onTap: () => _pick(context, ref, choice),
    );
  }

  Future<void> _pick(
    BuildContext context,
    WidgetRef ref,
    String? current,
  ) async {
    final l = AppLocalizations.of(context);
    final supported = {
      for (final loc in AppLocalizations.supportedLocales) localeTag(loc),
    };
    final tags = [
      for (final t in appLocaleTags)
        if (supported.contains(t)) t,
    ];
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            _Option(
              label: l.settingsLanguageSystem,
              selected: current == null,
              value: '',
            ),
            for (final t in tags)
              _Option(
                label: languageNames[t] ?? t,
                selected: current == t,
                value: t,
              ),
          ],
        ),
      ),
    );
    if (picked == null) return;
    await ref
        .read(localeChoiceProvider.notifier)
        .set(picked.isEmpty ? null : picked);
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.label,
    required this.selected,
    required this.value,
  });

  final String label;
  final bool selected;
  final String value;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(label),
    selected: selected,
    trailing: selected ? const Icon(AppIcons.check) : null,
    onTap: () => Navigator.pop(context, value),
  );
}
