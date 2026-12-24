import 'package:quick_actions/quick_actions.dart';

import '../domain/app_shortcut.dart';

class QuickActionsGateway implements ShortcutGateway {
  const QuickActionsGateway([this._plugin = const QuickActions()]);

  final QuickActions _plugin;

  @override
  Future<void> start(void Function(AppShortcut shortcut) onOpen) =>
      _plugin.initialize((type) {
        final shortcut = AppShortcut.values.asNameMap()[type];
        if (shortcut != null) onOpen(shortcut);
      });

  @override
  Future<void> setLabels(Map<AppShortcut, String> labels) =>
      _plugin.setShortcutItems([
        for (final MapEntry(key: shortcut, value: label) in labels.entries)
          ShortcutItem(
            type: shortcut.name,
            localizedTitle: label,
            icon: shortcut.icon,
          ),
      ]);
}
