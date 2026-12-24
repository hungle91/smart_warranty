import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'domain/app_shortcut.dart';

/// Bootstrap supplies the real one.
final shortcutGatewayProvider = Provider<ShortcutGateway>(
  (ref) => const NoShortcuts(),
);
