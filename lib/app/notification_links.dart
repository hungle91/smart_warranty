import 'package:go_router/go_router.dart';

import '../features/reminders/domain/notification_link.dart';

/// Opens what a tapped notification points at. Anything unusable lands on
/// Home, and an item is pushed on top of Home so Back returns there.
/// [clearHomeFilters] runs for the monthly digest only: its counts cover every
/// item, and an active filter hides the overview they match.
Future<void> openNotificationLink(
  GoRouter router,
  Future<bool> Function(String itemId) itemExists,
  String? payload, {
  required Future<bool> Function(String itemId) isCovered,
  required void Function() clearHomeFilters,
}) async {
  final routes = await notificationRoutes(
    payload,
    itemExists,
    isCovered: isCovered,
  );
  if (parseNotificationPayload(payload) is HomeLink) clearHomeFilters();
  router.go(routes.first);
  for (final route in routes.skip(1)) {
    router.push(route);
  }
}
