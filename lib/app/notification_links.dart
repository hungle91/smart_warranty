import 'package:go_router/go_router.dart';

import '../features/reminders/domain/notification_link.dart';

/// Opens what a tapped notification points at. Anything unusable lands on
/// Home, and an item is pushed on top of Home so Back returns there.
/// [clearHomeFilters] runs for the monthly digest only: its counts cover every
/// item, and an active filter hides the overview they match. So does the
/// search shortcut: a search inside a filter finds less than expected.
/// [askHome] hands Home what a shortcut wants from it.
Future<void> openNotificationLink(
  GoRouter router,
  Future<bool> Function(String itemId) itemExists,
  String? payload, {
  required Future<bool> Function(String itemId) isCovered,
  required void Function() clearHomeFilters,
  void Function(HomeRequest request)? askHome,
}) async {
  final routes = await notificationRoutes(
    payload,
    itemExists,
    isCovered: isCovered,
  );
  final link = parseNotificationPayload(payload);
  if (link is HomeLink ||
      link is HomeRequestLink && link.request == HomeRequest.search) {
    clearHomeFilters();
  }
  router.go(routes.first);
  for (final route in routes.skip(1)) {
    router.push(route);
  }
  // After the move, so that Home serves it as the screen in front.
  if (link is HomeRequestLink) askHome?.call(link.request);
}

/// A launcher shortcut only opens Home until setup is done, and while the
/// data cannot be read or written: there is nothing to add to or search.
/// Other links pass through.
String? shortcutOrHome(String? payload, {required bool allowed}) =>
    switch (parseNotificationPayload(payload)) {
      AddLink() || HomeRequestLink() when !allowed => null,
      _ => payload,
    };
