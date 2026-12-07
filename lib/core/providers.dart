import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:url_launcher/url_launcher.dart';

import 'crypto/crypto_service.dart';
import 'db/app_database.dart';
import 'files/attachment_store.dart';
import 'files/temp_dirs.dart';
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

final tempDirsProvider = Provider<TempDirs>(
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

/// Opens a link from the legal texts over the app (a Custom Tab), so the
/// reader returns to where they were.
final legalUrlOpenerProvider = Provider<Future<void> Function(Uri)>(
  (ref) => (uri) async {
    try {
      await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
    } on Object {
      // No browser to open the link: nothing more to do.
    }
  },
);

/// False when no app can handle the link.
final urlLauncherProvider = Provider<Future<bool> Function(Uri)>(
  (ref) => (uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Object {
      return false;
    }
  },
);

final clockProvider = Provider<Clock>((ref) => DateTime.now);

/// True when the database or the key could not be opened, so stored data
/// cannot be read.
final dataUnreadableProvider = Provider<bool>((ref) => false);

/// Set when the database file or the keystore failed to open. The stored data
/// is likely intact and a restart may open it; until then, writes would go to
/// a stand-in (an in-memory database) or fail.
final openFailureProvider = Provider<AppFailure?>((ref) => null);

/// Set once the keystore has failed on several launches in a row: a restart
/// alone is unlikely to help, so a key reset is offered as a way out.
final keystoreStuckProvider = Provider<bool>((ref) => false);

/// Offered when the database file is damaged and a copy from before the last
/// update is still on the phone (design section 4.4).
class SnapshotRestore {
  const SnapshotRestore({required this.takenAt, required this.request});

  final DateTime takenAt;

  /// Swaps the copy in on the next start; the caller restarts the app.
  final Future<void> Function() request;
}

final snapshotRestoreProvider = Provider<SnapshotRestore?>((ref) => null);

/// Offered when the database file is damaged: moves it aside on the next
/// start so a backup can be restored into an empty file (design section 4.4).
/// The caller restarts the app.
final freshStartProvider = Provider<Future<void> Function()?>((ref) => null);
