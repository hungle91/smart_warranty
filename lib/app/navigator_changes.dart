import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final navigatorChangesProvider = Provider<NavigatorChanges>((ref) {
  final changes = NavigatorChanges();
  ref.onDispose(changes.dispose);
  return changes;
});

/// Tells when a page, sheet or dialog opens or closes on the root navigator,
/// which the router does not report for sheets and dialogs.
class NavigatorChanges extends NavigatorObserver with ChangeNotifier {
  final _popups = <Route<dynamic>>{};

  bool get hasOpenDialog => _popups.isNotEmpty;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PopupRoute) _popups.add(route);
    notifyListeners();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _gone(route);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _gone(route);

  void _gone(Route<dynamic> route) {
    _popups.remove(route);
    notifyListeners();
  }
}
