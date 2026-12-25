import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/entitlements/feature_gate.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/backup/application/auto_backup_controller.dart';
import 'package:smart_warranty/features/backup/domain/auto_backup.dart';
import 'package:smart_warranty/features/backup/domain/backup_folder.dart';
import 'package:smart_warranty/features/backup/providers.dart';
import 'package:smart_warranty/features/entitlements/providers.dart';
import 'package:smart_warranty/features/reminders/providers.dart';

import '../../support/backup_folder_fakes.dart';
import '../../support/fakes.dart';

class _Trigger implements AutoBackupTrigger {
  var cancelled = 0;

  @override
  Future<void> request() async {}

  @override
  Future<void> cancel() async => cancelled++;
}

const _card = BackupFolderInfo(
  token: 'card-token',
  name: 'Card',
  place: BackupPlace.removable,
);

void main() {
  late FakeSettingsStore settings;
  late FakeBackupFolder folder;
  late FakeBackupKeyVault vault;
  late _Trigger trigger;
  late ProviderContainer container;
  late List<bool> runs;
  var allowed = true;
  var reschedules = 0;
  Object? keyError;
  Future<AutoBackupOutcome> Function()? run;

  setUp(() {
    settings = FakeSettingsStore();
    folder = FakeBackupFolder(place: BackupPlace.removable);
    vault = FakeBackupKeyVault();
    trigger = _Trigger();
    runs = [];
    allowed = true;
    reschedules = 0;
    keyError = null;
    run = null;
    container = ProviderContainer(
      overrides: [
        settingsStoreProvider.overrideWithValue(settings),
        backupFolderProvider.overrideWithValue(folder),
        backupKeyVaultProvider.overrideWithValue(vault),
        autoBackupTriggerProvider.overrideWithValue(trigger),
        // The length of the password stands for the password.
        backupKeyMakerProvider.overrideWithValue((password) async {
          if (keyError case final e?) throw e;
          return fakeBackupKey(password.length);
        }),
        backupKeyCheckProvider.overrideWithValue(
          (key, password) async =>
              key.mark == fakeBackupKey(password.length).mark,
        ),
        autoBackupRunProvider.overrideWithValue(({asked = false}) {
          runs.add(asked);
          return run?.call() ??
              Future.value(const AutoBackupSkipped(AutoBackupSkip.unchanged));
        }),
        featureGateProvider.overrideWithValue(
          (feature, {itemId}) async =>
              allowed ? const Allowed() : const Blocked(BlockReason.autoBackup),
        ),
        rescheduleNotificationsProvider.overrideWithValue(
          () async => reschedules++,
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(autoBackupProvider, (_, _) {});
  });

  AutoBackupController controller() =>
      container.read(autoBackupProvider.notifier);
  Future<AutoBackupStatus> status() =>
      container.read(autoBackupProvider.future);
  AutoBackupStore store() => container.read(autoBackupStoreProvider);

  /// Turns backups on and lets the first backup, which starts by itself, end.
  Future<void> turnOn([String password = 'password1']) async {
    expect(await controller().turnOn(password), isA<Ok<bool>>());
    await pumpEventQueue();
  }

  test('off until turned on, and only for those who may have them', () async {
    allowed = false;
    container.invalidate(autoBackupProvider);

    final first = await status();

    expect(first.config.enabled, isFalse);
    expect(first.allowed, isFalse);
    expect(first.running, isFalse);
    expect(first.haltAt(DateTime(2026)), isNull);
  });

  group('turning on', () {
    test('keeps a key of the password and the picked folder', () async {
      final result = await controller().turnOn('password1');
      await pumpEventQueue();

      expect((result as Ok<bool>).value, isTrue);
      final now = await status();
      expect(now.config.enabled, isTrue);
      expect(now.config.folder!.token, FakeBackupFolder.token);
      expect(now.config.installTag, matches(RegExp(r'^[a-z0-9]{4}$')));
      expect(now.config.keep, autoBackupDefaultKeep);
      expect(now.config.frequency, AutoBackupFrequency.daily);
      expect((vault.kept as Ok).value.mark, fakeBackupKey(9).mark);
    });

    test('starts the first backup at once', () async {
      await turnOn();

      expect(runs, [true]);
      expect((await status()).running, isFalse);
    });

    test('with no folder picked nothing changes', () async {
      folder.picked = () => null;

      final result = await controller().turnOn('password1');

      expect((result as Ok<bool>).value, isFalse);
      expect((await status()).config.enabled, isFalse);
      expect((vault.kept as Ok).value, isNull);
      expect(runs, isEmpty);
    });

    test('a picker that fails is told', () async {
      folder.failure = const UnknownFailure('no picker');

      expect(await controller().turnOn('password1'), isA<Err<bool>>());
      expect((await status()).config.enabled, isFalse);
    });

    test('a key that cannot be kept gives the folder back', () async {
      vault.writeFailure = const CryptoFailure('keystore');

      final result = await controller().turnOn('password1');

      expect((result as Err<bool>).failure, isA<CryptoFailure>());
      expect(folder.releasedTokens, [FakeBackupFolder.token]);
      expect((await status()).config.enabled, isFalse);
      expect(runs, isEmpty);
    });

    test('a key that cannot be made gives the folder back', () async {
      keyError = StateError('no isolate');

      final result = await controller().turnOn('password1');

      expect((result as Err<bool>).failure, isA<CryptoFailure>());
      expect(folder.releasedTokens, [FakeBackupFolder.token]);
      expect((vault.kept as Ok).value, isNull);
    });

    test('lifts a pause and forgets what earlier runs noted', () async {
      await store().writeConfig(
        const AutoBackupConfig(paused: true, installTag: 'k3x9', keep: 5),
      );
      await store().writeState(
        const AutoBackupState().failed(
          at: DateTime.utc(2026, 12, 1),
          problem: AutoBackupProblem.folderLost,
        ),
      );
      container.invalidate(autoBackupProvider);

      await turnOn();

      final now = await status();
      expect(now.config.paused, isFalse);
      expect(now.config.installTag, 'k3x9');
      expect(now.config.keep, 5);
      expect(now.state.failingSince, isNull);
    });
  });

  test('turning off keeps the files and the options, and no key', () async {
    await turnOn();
    await controller().setKeep(10);
    await controller().setFrequency(AutoBackupFrequency.weekly);
    final tag = (await status()).config.installTag;
    reschedules = 0;

    await controller().turnOff();

    final now = await status();
    expect(now.config.enabled, isFalse);
    expect(now.config.folder, isNull);
    expect(now.config.installTag, tag);
    expect(
      (now.config.keep, now.config.frequency),
      (10, AutoBackupFrequency.weekly),
    );
    expect(folder.releasedTokens, [FakeBackupFolder.token]);
    expect(folder.files, isEmpty);
    expect((vault.kept as Ok).value, isNull);
    expect(trigger.cancelled, 1);
    expect(reschedules, 1);
  });

  group('changing the folder', () {
    setUp(() async {
      await turnOn();
      await store().writeState(
        const AutoBackupState().succeeded(
          at: DateTime.utc(2026, 12, 24),
          digest: 'abc',
          bytes: 100,
          versions: 3,
        ),
      );
      container.invalidate(autoBackupProvider);
      runs.clear();
    });

    test('gives the old one back and starts a whole backup', () async {
      folder.picked = () => _card;

      final result = await controller().changeFolder();
      await pumpEventQueue();

      expect((result as Ok<bool>).value, isTrue);
      final now = await status();
      expect(now.config.folder!.token, _card.token);
      expect(now.config.folder!.name, 'Card');
      // The last backup is in the other folder: this one holds none yet.
      expect(now.state.lastDigest, isEmpty);
      expect(now.state.versions, 0);
      expect(folder.releasedTokens, [FakeBackupFolder.token]);
      expect(runs, [true]);
    });

    test('the same folder picked again keeps its access', () async {
      final result = await controller().changeFolder();
      await pumpEventQueue();

      expect((result as Ok<bool>).value, isTrue);
      expect(folder.releasedTokens, isEmpty);
      expect((await status()).state.lastDigest, isEmpty);
    });

    test('with no folder picked nothing changes', () async {
      folder.picked = () => null;

      final result = await controller().changeFolder();

      expect((result as Ok<bool>).value, isFalse);
      final now = await status();
      expect(now.config.folder!.token, FakeBackupFolder.token);
      expect(now.state.versions, 3);
      expect(runs, isEmpty);
    });

    test('a picker that fails is told and nothing changes', () async {
      folder.failure = const UnknownFailure('no picker');

      expect(await controller().changeFolder(), isA<Err<bool>>());
      expect((await status()).state.versions, 3);
    });
  });

  test('the options are kept as they are set', () async {
    await turnOn();

    await controller().setFrequency(AutoBackupFrequency.weekly);
    await controller().setKeep(5);
    await controller().setThumbnailsOnly(true);

    final config = (await store().read()).config;
    expect(
      (config.frequency, config.keep, config.thumbnailsOnly),
      (AutoBackupFrequency.weekly, 5, true),
    );
    expect((await status()).config.keep, 5);
  });

  test('resume lifts the pause of a key reset', () async {
    await turnOn();
    await store().writeConfig(
      (await store().read()).config.copyWith(paused: true),
    );

    await controller().resume();

    expect((await status()).config.paused, isFalse);
  });

  group('the password', () {
    test('is checked against the kept key', () async {
      await turnOn('password1');

      expect(await controller().checkPassword('password1'), isTrue);
      expect(await controller().checkPassword('password'), isFalse);
    });

    test('cannot be checked without a key', () async {
      expect(await controller().checkPassword('password1'), isNull);

      vault.kept = const Err(KeyMissingFailure());
      expect(await controller().checkPassword('password1'), isNull);
    });

    test('a new one replaces the key and ends a lost key', () async {
      await turnOn('password1');
      await store().writeState(
        const AutoBackupState().failed(
          at: DateTime.utc(2026, 12, 20),
          problem: AutoBackupProblem.keyLost,
        ),
      );
      reschedules = 0;

      final result = await controller().changePassword('longer password');

      expect(result, isA<Ok<void>>());
      expect((vault.kept as Ok).value.mark, fakeBackupKey(15).mark);
      expect(await controller().checkPassword('password1'), isFalse);
      expect((await status()).state.failingSince, isNull);
      expect(reschedules, 1);
    });

    test('a new one leaves a failure of the folder as it is', () async {
      await turnOn();
      await store().writeState(
        const AutoBackupState().failed(
          at: DateTime.utc(2026, 12, 20),
          problem: AutoBackupProblem.folderLost,
        ),
      );

      await controller().changePassword('longer password');

      expect((await status()).state.problem, AutoBackupProblem.folderLost);
    });

    test('a new one that cannot be kept leaves the old key', () async {
      await turnOn('password1');
      vault.writeFailure = const CryptoFailure('keystore');

      final result = await controller().changePassword('longer password');

      expect(result, isA<Err<void>>());
      expect(await controller().checkPassword('password1'), isTrue);
    });
  });

  group('a backup now', () {
    setUp(() async {
      await turnOn();
      runs.clear();
      reschedules = 0;
    });

    test('shows as running until it ends, then tells its outcome', () async {
      final done = Completer<AutoBackupOutcome>();
      run = () => done.future;

      final asked = controller().backUpNow();
      await pumpEventQueue();
      expect((await status()).running, isTrue);
      // A second one is not started on top of it.
      final second = await controller().backUpNow() as AutoBackupSkipped;
      expect(second.reason, AutoBackupSkip.busy);

      done.complete(
        const AutoBackupWritten(name: 'a.swbackup', bytes: 10, versions: 1),
      );

      expect(await asked, isA<AutoBackupWritten>());
      expect((await status()).running, isFalse);
      expect(runs, [true]);
      expect(reschedules, 1);
    });

    test('a run that throws is a failure that may pass', () async {
      run = () => Future.error(StateError('db'));

      final outcome = await controller().backUpNow() as AutoBackupFailed;

      expect(outcome.problem, AutoBackupProblem.temporary);
      expect((await status()).running, isFalse);
    });

    test('what the run noted shows afterwards', () async {
      run = () async {
        await store().writeState(
          const AutoBackupState().failed(
            at: DateTime.utc(2026, 12, 25),
            problem: AutoBackupProblem.folderLost,
          ),
        );
        return const AutoBackupFailed(
          AutoBackupProblem.folderLost,
          PermissionDeniedFailure(),
        );
      };

      await controller().backUpNow();

      expect(
        (await status()).haltAt(DateTime.utc(2026, 12, 25)),
        AutoBackupHalt.folderLost,
      );
    });
  });
}
