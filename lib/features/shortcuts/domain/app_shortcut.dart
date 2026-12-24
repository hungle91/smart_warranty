/// Launcher shortcuts, shown on a long press of the app icon, in this order.
///
/// Native contract: [name] is the shortcut's type id, and [icon] names a
/// template image the platform ships: `res/drawable/<icon>.xml` on Android
/// (kept from resource shrinking in `res/raw/keep.xml`), an image set of the
/// same name in the asset catalog on iOS.
enum AppShortcut {
  scan('ic_shortcut_scan', 'sw://scan'),
  add('ic_shortcut_add', 'sw://add'),
  search('ic_shortcut_search', 'sw://search');

  const AppShortcut(this.icon, this.link);

  final String icon;

  /// Opened like a notification link, see `parseNotificationPayload`.
  final String link;
}

abstract interface class ShortcutGateway {
  /// [onOpen] runs for the shortcut that started the app, if one did, and for
  /// every one tapped later.
  Future<void> start(void Function(AppShortcut shortcut) onOpen);

  /// Publishes the shortcuts with their labels in the app's language.
  Future<void> setLabels(Map<AppShortcut, String> labels);
}

class NoShortcuts implements ShortcutGateway {
  const NoShortcuts();

  @override
  Future<void> start(void Function(AppShortcut shortcut) onOpen) async {}

  @override
  Future<void> setLabels(Map<AppShortcut, String> labels) async {}
}
