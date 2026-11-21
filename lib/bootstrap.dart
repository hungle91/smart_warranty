import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app/app.dart';
import 'core/crypto/crypto_service.dart';
import 'core/crypto/key_manager.dart';
import 'core/db/app_database.dart';
import 'core/providers.dart';
import 'core/utils/result.dart';

/// Init order (design section 10): DB/settings first; RevenueCat, Firebase, scheduler after first frame.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  final dir = await getApplicationDocumentsDirectory();
  final dbFile = File(p.join(dir.path, 'db.sqlite'));
  final dbExists = await dbFile.exists();

  final key = await KeyManager(const FlutterSecureStorage())
      .loadOrCreate(dbExists: dbExists);
  final db = AppDatabase(NativeDatabase.createInBackground(dbFile));
  final settings = await db.readSettings();

  runApp(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        initialSettingsProvider.overrideWithValue(settings),
        cryptoServiceProvider.overrideWithValue(switch (key) {
          Ok(:final value) => Ok(CryptoService(value)),
          Err(:final failure) => Err(failure),
        }),
      ],
      child: const SmartWarrantyApp(),
    ),
  );
}
