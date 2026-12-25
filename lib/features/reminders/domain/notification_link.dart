sealed class NotificationLink {
  const NotificationLink();
}

class BackupLink extends NotificationLink {
  const BackupLink();
}

/// The notice that automatic backups keep failing.
class AutoBackupLink extends NotificationLink {
  const AutoBackupLink();
}

class HomeLink extends NotificationLink {
  const HomeLink();
}

class ItemLink extends NotificationLink {
  const ItemLink(this.itemId, this.reminderId);

  final String itemId;
  final String? reminderId;

  bool get isWarranty => reminderId?.startsWith('warranty:') ?? false;
  bool get isMaintenance => reminderId?.startsWith('maintenance:') ?? false;
  bool get isRepair => reminderId?.startsWith('repair:') ?? false;
}

class RemindersLink extends NotificationLink {
  const RemindersLink();
}

class AddLink extends NotificationLink {
  const AddLink();
}

/// A launcher shortcut that lands on Home and has it do [request].
class HomeRequestLink extends NotificationLink {
  const HomeRequestLink(this.request);

  final HomeRequest request;
}

enum HomeRequest { quickAdd, search }

final _idPattern = RegExp(r'^[0-9a-f-]{36}$');
final _reminderIdPattern = RegExp(
  r'^((warranty|return|repair):[0-9a-f-]{36}:\d+|(custom|maintenance):[0-9a-f-]{36})$',
);

/// Null when the payload is not one of ours or carries a malformed id.
NotificationLink? parseNotificationPayload(String? payload) {
  if (payload == null) return null;
  final uri = Uri.tryParse(payload);
  if (uri == null || uri.scheme != 'sw') return null;
  if (uri.host == 'reminders') return const RemindersLink();
  if (uri.host == 'backup') {
    return uri.path == '/auto' ? const AutoBackupLink() : const BackupLink();
  }
  if (uri.host == 'home') return const HomeLink();
  if (uri.host == 'add') return const AddLink();
  if (uri.host == 'scan') return const HomeRequestLink(HomeRequest.quickAdd);
  if (uri.host == 'search') return const HomeRequestLink(HomeRequest.search);
  if (uri.host != 'item' || uri.pathSegments.length != 1) return null;
  final itemId = uri.pathSegments.single;
  if (!_idPattern.hasMatch(itemId)) return null;
  final reminderId = uri.queryParameters['r'];
  return ItemLink(
    itemId,
    reminderId != null && _reminderIdPattern.hasMatch(reminderId)
        ? reminderId
        : null,
  );
}

/// Locations to open, in order. The first is a `go`, the rest are pushed on
/// top so Back from an item returns to Home. A warranty reminder also opens
/// the check-up while [isCovered] says the item still has cover, and a repair
/// warranty reminder opens the item's service history, and a maintenance
/// reminder its plans.
Future<List<String>> notificationRoutes(
  String? payload,
  Future<bool> Function(String itemId) itemExists, {
  required Future<bool> Function(String itemId) isCovered,
}) async {
  switch (parseNotificationPayload(payload)) {
    case RemindersLink():
      return const ['/reminders'];
    case BackupLink():
      return const ['/', '/backup'];
    case AutoBackupLink():
      // A page of the Settings tab, which a `go` puts under it.
      return const ['/settings/auto-backup'];
    case ItemLink(
      :final itemId,
      :final isWarranty,
      :final isRepair,
      :final isMaintenance,
    ):
      if (!await itemExists(itemId)) return const ['/'];
      return [
        '/',
        '/item/$itemId',
        if (isWarranty && await isCovered(itemId)) '/item/$itemId/checkup',
        if (isRepair) '/item/$itemId/service',
        if (isMaintenance) '/item/$itemId/maintenance',
      ];
    case AddLink():
      return const ['/', '/item/new'];
    case HomeLink():
    case HomeRequestLink():
    case null:
      return const ['/'];
  }
}
