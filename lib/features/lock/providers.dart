import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'application/lock_controller.dart';
import 'application/lock_ports.dart';
import 'data/local_auth_gateway.dart';
import 'data/platform_secure_window.dart';

final authGatewayProvider = Provider<AuthGateway>((ref) => LocalAuthGateway());

final secureWindowProvider = Provider<SecureWindow>(
  (ref) => const PlatformSecureWindow(),
);

final lockControllerProvider = NotifierProvider<LockController, LockState>(
  LockController.new,
);

/// A notification link that arrived while the app was locked.
final pendingLinkProvider = NotifierProvider<PendingLink, String?>(
  PendingLink.new,
);

class PendingLink extends Notifier<String?> {
  @override
  String? build() => null;

  void hold(String payload) => state = payload;

  String? take() {
    final held = state;
    state = null;
    return held;
  }
}

/// Opens a notification link; bootstrap supplies the real one.
final linkOpenerProvider = Provider<Future<void> Function(String payload)>(
  (ref) => (_) async {},
);
