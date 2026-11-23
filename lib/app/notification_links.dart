import 'package:go_router/go_router.dart';

import '../features/reminders/domain/notification_link.dart';

/// Opens what a tapped notification points at. Anything unusable lands on
/// Home, and an item is pushed on top of Home so Back returns there.
Future<void> openNotificationLink(
  GoRouter router,
  Future<bool> Function(String itemId) itemExists,
  String? payload,
) async {
  final routes = await notificationRoutes(payload, itemExists);
  router.go(routes.first);
  for (final route in routes.skip(1)) {
    router.push(route);
  }
}
