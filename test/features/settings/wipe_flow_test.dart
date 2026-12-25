import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:smart_warranty/core/crypto/key_manager.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/settings_store.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/onboarding/providers.dart';
import 'package:smart_warranty/features/settings/application/data_wiper.dart';

void main() {
  test(
    'after a wipe the DB and key are gone and onboarding shows again',
    () async {
      FlutterSecureStorage.setMockInitialValues({'dek_v1': 'AAAA'});
      const storage = KeyManager.dekStorage;
      final dir = await Directory.systemTemp.createTemp('wipe_flow');
      addTearDown(() => dir.delete(recursive: true));
      final file = File(p.join(dir.path, 'db.sqlite'));

      var db = AppDatabase(NativeDatabase(file));
      await SettingsStore(db).write(onboardingDoneKey, 'true');
      expect((await db.readSettings())[onboardingDoneKey], 'true');

      final ok = await DataWiper(
        dataDir: dir,
        tempDirs: const [],
        cancelNotifications: () async {},
        cancelDailyJob: () async {},
        forgetAutoBackup: () async {},
        closeDb: () => db.close(),
        deleteKey: () => KeyManager().delete(),
      )();

      expect(ok, isTrue);
      expect(file.existsSync(), isFalse);
      expect(await storage.read(key: 'dek_v1'), isNull);

      final reopened = await KeyManager().loadOrCreate(dbExists: false);
      expect(reopened, isA<Ok>());
      db = AppDatabase(NativeDatabase(file));
      addTearDown(db.close);
      final settings = await db.readSettings();
      expect(settings.containsKey(onboardingDoneKey), isFalse);

      final container = ProviderContainer(
        overrides: [initialSettingsProvider.overrideWithValue(settings)],
      );
      addTearDown(container.dispose);
      expect(container.read(onboardingDoneProvider), isFalse);
    },
  );
}
