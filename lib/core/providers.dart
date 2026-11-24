import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:url_launcher/url_launcher.dart';

import 'crypto/crypto_service.dart';
import 'db/app_database.dart';
import 'files/attachment_store.dart';
import 'settings_store.dart';
import 'utils/clock.dart';
import 'utils/result.dart';

final appDatabaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('override in bootstrap'),
);

final cryptoServiceProvider = Provider<Result<CryptoService>>(
  (ref) => throw UnimplementedError('override in bootstrap'),
);

final initialSettingsProvider = Provider<Map<String, String>>(
  (ref) => throw UnimplementedError('override in bootstrap'),
);

final attachmentStoreProvider = Provider<Result<AttachmentStore>>(
  (ref) => throw UnimplementedError('override in bootstrap'),
);

final settingsStoreProvider = Provider<SettingsStore>(
  (ref) => SettingsStore(ref.watch(appDatabaseProvider)),
);

final urlOpenerProvider = Provider<Future<void> Function(Uri)>(
  (ref) => (uri) async {
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Object {
      // No browser to open the link: nothing more to do.
    }
  },
);

final clockProvider = Provider<Clock>((ref) => DateTime.now);

final dbFailureProvider = Provider<AppFailure?>(
  (ref) => throw UnimplementedError('override in bootstrap'),
);
