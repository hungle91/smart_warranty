import 'package:flutter_riverpod/flutter_riverpod.dart';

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

final clockProvider = Provider<Clock>((ref) => DateTime.now);

final dbFailureProvider = Provider<AppFailure?>(
  (ref) => throw UnimplementedError('override in bootstrap'),
);
