import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/entitlements/feature_gate.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/core/widgets/notice_card.dart';
import 'package:smart_warranty/features/backup/application/auto_backup_controller.dart';
import 'package:smart_warranty/features/backup/domain/auto_backup.dart';
import 'package:smart_warranty/features/backup/domain/backup_folder.dart';
import 'package:smart_warranty/features/backup/presentation/auto_backup_page.dart';
import 'package:smart_warranty/features/backup/presentation/auto_backup_setup_page.dart';
import 'package:smart_warranty/features/backup/providers.dart';
import 'package:smart_warranty/features/entitlements/providers.dart';
import 'package:smart_warranty/features/reminders/providers.dart';

import '../../support/backup_folder_fakes.dart';
import '../../support/fakes.dart';

final _now = DateTime(2026, 12, 25, 10);

class _Trigger implements AutoBackupTrigger {
  @override
  Future<void> request() async {}

  @override
  Future<void> cancel() async {}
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
  late List<bool> runs;
  var allowed = true;
  var countsFiles = true;
  Future<AutoBackupOutcome> Function()? run;

  setUp(() {
    settings = FakeSettingsStore();
    folder = FakeBackupFolder(place: BackupPlace.removable);
    vault = FakeBackupKeyVault();
    runs = [];
    allowed = true;
    countsFiles = true;
    run = null;
  });

  /// Backups turned on, as the settings hold them.
  void turnedOn({
    BackupPlace place = BackupPlace.removable,
    bool paused = false,
    AutoBackupState state = const AutoBackupState(),
  }) {
    settings.written
      ..addAll(
        AutoBackupConfig(
          enabled: true,
          folder: BackupFolderInfo(
            token: FakeBackupFolder.token,
            name: 'Backups',
            place: place,
          ),
          installTag: 'k3x9',
          paused: paused,
        ).toMap(),
      )
      ..addAll(state.toMap());
    vault.kept = Ok(fakeBackupKey(9));
  }

  AutoBackupState failing(AutoBackupProblem problem, {int daysAgo = 0}) =>
      const AutoBackupState().failed(
        at: _now.subtract(Duration(days: daysAgo)),
        problem: problem,
      );

  Future<void> pump(WidgetTester tester, {String at = autoBackupPath}) async {
    tester.view.physicalSize = const Size(800, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: at,
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Consumer(
            builder: (context, ref, _) => Scaffold(
              body: TextButton(
                onPressed: () => openAutoBackup(context, ref),
                child: const Text('open'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: autoBackupPath,
          builder: (_, _) => const AutoBackupPage(),
        ),
        GoRoute(
          path: autoBackupSetupPath,
          builder: (_, state) => AutoBackupSetupPage(
            passwordOnly: state.uri.queryParameters['password'] == '1',
          ),
        ),
        GoRoute(
          path: '/paywall',
          builder: (context, state) => Scaffold(
            body: Column(
              children: [
                Text('paywall ${state.uri.queryParameters['reason']}'),
                TextButton(
                  onPressed: () {
                    allowed = true;
                    context.pop(true);
                  },
                  child: const Text('buy'),
                ),
                TextButton(
                  onPressed: () => context.pop(false),
                  child: const Text('close'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsStoreProvider.overrideWithValue(settings),
          clockProvider.overrideWithValue(() => _now),
          backupFolderProvider.overrideWithValue(folder),
          backupKeyVaultProvider.overrideWithValue(vault),
          autoBackupTriggerProvider.overrideWithValue(_Trigger()),
          backupKeyMakerProvider.overrideWithValue(
            (password) async => fakeBackupKey(password.length),
          ),
          backupKeyCheckProvider.overrideWithValue(
            (key, password) async =>
                key.mark == fakeBackupKey(password.length).mark,
          ),
          autoBackupRunProvider.overrideWithValue(({asked = false}) {
            runs.add(asked);
            return run?.call() ??
                Future.value(const AutoBackupSkipped(AutoBackupSkip.unchanged));
          }),
          autoBackupEstimateProvider.overrideWith(
            (ref, thumbnailsOnly) async =>
                countsFiles ? (thumbnailsOnly ? 2 : 12) * 1024 * 1024 : null,
          ),
          featureGateProvider.overrideWithValue(
            (feature, {itemId}) async => allowed
                ? const Allowed()
                : const Blocked(BlockReason.autoBackup),
          ),
          rescheduleNotificationsProvider.overrideWithValue(() async {}),
        ],
        child: MaterialApp.router(
          locale: const Locale('en'),
          theme: buildTheme(Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  AutoBackupConfig config() => AutoBackupConfig.fromMap(settings.written);
  AutoBackupState state() => AutoBackupState.fromMap(settings.written);
  Switch master(WidgetTester tester) =>
      tester.widget<Switch>(find.byType(Switch).first);

  Future<void> typePassword(WidgetTester tester, String password) async {
    await tester.enterText(find.byKey(const Key('backup-password')), password);
    await tester.enterText(
      find.byKey(const Key('backup-password-confirm')),
      password,
    );
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
  }

  FilledButton primary(WidgetTester tester, String label) =>
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, label));

  group('turned off', () {
    testWidgets('says what it does and shows only the switch', (tester) async {
      await pump(tester);

      expect(find.textContaining('saves an encrypted backup'), findsOneWidget);
      expect(master(tester).value, isFalse);
      expect(find.text('Back up now'), findsNothing);
      expect(find.text('How often'), findsNothing);
    });

    testWidgets('Free sees the paywall and stays off when it is closed', (
      tester,
    ) async {
      allowed = false;
      await pump(tester);

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(find.text('paywall auto_backup'), findsOneWidget);

      await tester.tap(find.text('close'));
      await tester.pumpAndSettle();
      expect(find.byType(AutoBackupSetupPage), findsNothing);
      expect(master(tester).value, isFalse);
    });

    testWidgets('a purchase goes on to the password', (tester) async {
      allowed = false;
      await pump(tester);

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      await tester.tap(find.text('buy'));
      await tester.pumpAndSettle();

      expect(find.byType(AutoBackupSetupPage), findsOneWidget);
    });
  });

  group('turning on', () {
    testWidgets('asks for a password, then for a folder', (tester) async {
      await pump(tester);
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      expect(find.text('Set a password for the backup'), findsOneWidget);
      expect(primary(tester, 'Continue').onPressed, isNull);
      await typePassword(tester, 'password1');
      await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
      await tester.pumpAndSettle();

      expect(find.text('Choose where the backups go'), findsOneWidget);
      expect(find.textContaining('Documents/SmartWarranty'), findsOneWidget);
      expect(find.textContaining('memory card'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Choose a folder'));
      await tester.pumpAndSettle();

      expect(find.byType(AutoBackupSetupPage), findsNothing);
      expect(master(tester).value, isTrue);
      expect(config().enabled, isTrue);
      expect(config().folder!.token, FakeBackupFolder.token);
      expect((vault.kept as Ok).value.mark, fakeBackupKey(9).mark);
      // The first backup started by itself.
      expect(runs, [true]);
    });

    testWidgets('a short or mistyped password does not go on', (tester) async {
      await pump(tester, at: autoBackupSetupPath);

      await tester.enterText(find.byKey(const Key('backup-password')), 'short');
      await tester.enterText(
        find.byKey(const Key('backup-password-confirm')),
        'short',
      );
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
      expect(primary(tester, 'Continue').onPressed, isNull);

      await tester.enterText(
        find.byKey(const Key('backup-password')),
        'password1',
      );
      await tester.pumpAndSettle();
      expect(find.text('Passwords do not match'), findsOneWidget);
      expect(primary(tester, 'Continue').onPressed, isNull);
    });

    testWidgets('with no folder picked the step stays, and Back keeps the '
        'password', (tester) async {
      folder.picked = () => null;
      await pump(tester, at: autoBackupSetupPath);
      await typePassword(tester, 'password1');
      await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Choose a folder'));
      await tester.pumpAndSettle();
      expect(find.text('Choose where the backups go'), findsOneWidget);
      expect(config().enabled, isFalse);

      await tester.tap(find.widgetWithText(OutlinedButton, 'Back'));
      await tester.pumpAndSettle();
      expect(find.text('Set a password for the backup'), findsOneWidget);
      expect(primary(tester, 'Continue').onPressed, isNotNull);
    });

    testWidgets('a folder that cannot be picked is told', (tester) async {
      folder.failure = const UnknownFailure('no picker');
      await pump(tester, at: autoBackupSetupPath);
      await typePassword(tester, 'password1');
      await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Choose a folder'));
      await tester.pumpAndSettle();

      expect(find.text('Something went wrong. Try again.'), findsOneWidget);
      expect(find.text('Choose where the backups go'), findsOneWidget);
    });
  });

  group('turned on', () {
    testWidgets('shows the last backup, what is kept and the options', (
      tester,
    ) async {
      turnedOn(
        state: const AutoBackupState().succeeded(
          at: _now.subtract(const Duration(days: 2)),
          digest: 'abc',
          bytes: 5 * 1024 * 1024,
          versions: 3,
        ),
      );
      await pump(tester);

      expect(master(tester).value, isTrue);
      expect(find.text('Last backup: 2 days ago'), findsOneWidget);
      expect(find.text('3 backups in the folder · 5 MB'), findsOneWidget);
      expect(find.text('Daily'), findsOneWidget);
      expect(find.text('About 12 MB each × 3'), findsOneWidget);
      expect(
        find.text('Smaller file, about 2 MB. Receipts stay in full.'),
        findsOneWidget,
      );
      expect(find.text('Backups'), findsOneWidget);
      expect(find.byType(NoticeCard), findsNothing);
      expect(find.textContaining('saves an encrypted backup'), findsNothing);
    });

    testWidgets('with no files to count, the last backup gives the size', (
      tester,
    ) async {
      countsFiles = false;
      turnedOn(
        state: const AutoBackupState().succeeded(
          at: _now,
          digest: 'abc',
          bytes: 7 * 1024,
          versions: 1,
        ),
      );
      await pump(tester);

      expect(find.text('About 7 KB each × 3'), findsOneWidget);
      expect(find.textContaining('Smaller file'), findsNothing);
    });

    testWidgets('with nothing to go by, no size is made up', (tester) async {
      countsFiles = false;
      turnedOn();
      await pump(tester);

      expect(find.textContaining('each ×'), findsNothing);
    });

    testWidgets('before the first backup it says there is none', (
      tester,
    ) async {
      turnedOn();
      await pump(tester);

      expect(find.text('Last backup: Never'), findsOneWidget);
      expect(find.textContaining('in the folder'), findsNothing);
    });

    testWidgets('a folder on the phone itself always carries a warning', (
      tester,
    ) async {
      turnedOn(place: BackupPlace.device);
      await pump(tester);

      expect(find.text('The backups are on this phone itself'), findsOneWidget);
    });

    testWidgets('how often and how many are picked from a sheet', (
      tester,
    ) async {
      turnedOn();
      await pump(tester);

      await tester.tap(find.text('How often'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Weekly'));
      await tester.pumpAndSettle();
      expect(config().frequency, AutoBackupFrequency.weekly);
      expect(find.text('Weekly'), findsOneWidget);

      await tester.tap(find.text('Backups to keep'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('10'));
      await tester.pumpAndSettle();
      expect(config().keep, 10);
      expect(find.text('About 12 MB each × 10'), findsOneWidget);
    });

    testWidgets('thumbnails only is a switch, and changes the estimate', (
      tester,
    ) async {
      turnedOn();
      await pump(tester);

      await tester.tap(find.text('Keep thumbnails only'));
      await tester.pumpAndSettle();

      expect(config().thumbnailsOnly, isTrue);
      expect(find.text('About 2 MB each × 3'), findsOneWidget);
    });

    testWidgets('turning off asks first and keeps the files', (tester) async {
      turnedOn();
      await pump(tester);

      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();
      expect(find.text('Turn off automatic backup?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(config().enabled, isTrue);

      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Turn off'));
      await tester.pumpAndSettle();

      expect(config().enabled, isFalse);
      expect(master(tester).value, isFalse);
      expect(folder.releasedTokens, [FakeBackupFolder.token]);
      expect((vault.kept as Ok).value, isNull);
    });
  });

  group('a backup now', () {
    Future<void> tapNow(WidgetTester tester) async {
      await tester.tap(find.widgetWithText(FilledButton, 'Back up now'));
      await tester.pumpAndSettle();
    }

    testWidgets('tells that it was saved', (tester) async {
      turnedOn();
      run = () async =>
          const AutoBackupWritten(name: 'a.swbackup', bytes: 10, versions: 1);
      await pump(tester);

      await tapNow(tester);

      expect(runs, [true]);
      expect(find.text('Backup saved'), findsOneWidget);
    });

    testWidgets('tells when nothing changed, and when another one runs', (
      tester,
    ) async {
      turnedOn();
      await pump(tester);

      await tapNow(tester);
      expect(find.text('Already up to date'), findsOneWidget);

      run = () async => const AutoBackupSkipped(AutoBackupSkip.busy);
      await tapNow(tester);
      expect(
        find.text(
          'Another backup or restore is running. Try again in a moment.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('tells a failure and shows what the run noted', (tester) async {
      turnedOn();
      run = () async {
        settings.written.addAll(failing(AutoBackupProblem.folderLost).toMap());
        return const AutoBackupFailed(
          AutoBackupProblem.folderLost,
          PermissionDeniedFailure(),
        );
      };
      await pump(tester);

      await tapNow(tester);

      expect(find.text('The backup could not be saved'), findsOneWidget);
      expect(find.text('The backup folder cannot be reached'), findsOneWidget);
    });

    testWidgets('holds the page still while it runs', (tester) async {
      turnedOn();
      final done = Completer<AutoBackupOutcome>();
      run = () => done.future;
      await pump(tester);

      await tester.tap(find.widgetWithText(FilledButton, 'Back up now'));
      await tester.pump();
      await tester.pump();

      expect(find.text('Backing up…'), findsOneWidget);
      expect(find.text('Back up now'), findsNothing);
      expect(master(tester).onChanged, isNull);

      done.complete(const AutoBackupSkipped(AutoBackupSkip.unchanged));
      await tester.pumpAndSettle();
      expect(find.text('Back up now'), findsOneWidget);
      expect(master(tester).onChanged, isNotNull);
    });
  });

  group('what stands in the way', () {
    testWidgets('a pause after a key reset is lifted by the user', (
      tester,
    ) async {
      turnedOn(paused: true);
      await pump(tester);

      expect(
        find.text('Paused after the encryption key was reset'),
        findsOneWidget,
      );
      expect(primary(tester, 'Back up now').onPressed, isNull);

      await tester.tap(find.text('Continue backing up'));
      await tester.pumpAndSettle();

      expect(config().paused, isFalse);
      expect(find.byType(NoticeCard), findsNothing);
      expect(primary(tester, 'Back up now').onPressed, isNotNull);
    });

    testWidgets('an ended Premium keeps everything and offers the upgrade', (
      tester,
    ) async {
      allowed = false;
      turnedOn();
      await pump(tester);

      expect(find.text('Paused because Premium has ended'), findsOneWidget);
      expect(master(tester).value, isTrue);
      expect(primary(tester, 'Back up now').onPressed, isNull);

      await tester.tap(find.text('Upgrade'));
      await tester.pumpAndSettle();
      expect(find.text('paywall auto_backup'), findsOneWidget);
    });

    testWidgets('a lost folder is picked again, with no question', (
      tester,
    ) async {
      turnedOn(state: failing(AutoBackupProblem.folderLost));
      folder.picked = () => _card;
      await pump(tester);

      expect(find.text('The backup folder cannot be reached'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Choose a folder'));
      await tester.pumpAndSettle();

      expect(find.text('Change the folder?'), findsNothing);
      expect(config().folder!.token, _card.token);
      expect(state().failingSince, isNull);
      expect(find.text('The backup folder cannot be reached'), findsNothing);
      expect(find.text('Card'), findsOneWidget);
      expect(runs, [true]);
    });

    testWidgets('a lost key asks for the password again', (tester) async {
      turnedOn(state: failing(AutoBackupProblem.keyLost));
      await pump(tester);

      expect(find.text('Set the backup password again'), findsOneWidget);
      await tester.tap(
        find.widgetWithText(FilledButton, 'Change the password'),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AutoBackupSetupPage), findsOneWidget);
      expect(find.text('Choose where the backups go'), findsNothing);
    });

    testWidgets('a failure that may pass is calm at first, then told', (
      tester,
    ) async {
      turnedOn(state: failing(AutoBackupProblem.temporary, daysAgo: 1));
      await pump(tester);
      expect(
        find.text(
          'The last backup could not be saved. The app will try again by '
          'itself.',
        ),
        findsOneWidget,
      );
      expect(find.text('Automatic backup is not working'), findsNothing);
    });

    testWidgets('a failure that lasted is told with what to check', (
      tester,
    ) async {
      turnedOn(
        state: failing(
          AutoBackupProblem.temporary,
          daysAgo: autoBackupAlertAfter.inDays,
        ),
      );
      await pump(tester);

      expect(find.text('Automatic backup is not working'), findsOneWidget);
      expect(find.textContaining('has free space'), findsOneWidget);
      expect(primary(tester, 'Back up now').onPressed, isNotNull);
    });
  });

  group('the folder', () {
    testWidgets('is changed after saying what happens to the old backups', (
      tester,
    ) async {
      turnedOn();
      folder.picked = () => _card;
      await pump(tester);

      await tester.tap(find.text('Folder'));
      await tester.pumpAndSettle();
      expect(find.text('Change the folder?'), findsOneWidget);
      expect(find.textContaining('stay there'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(config().folder!.token, FakeBackupFolder.token);

      await tester.tap(find.text('Folder'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Choose a folder'));
      await tester.pumpAndSettle();

      expect(config().folder!.token, _card.token);
      expect(folder.releasedTokens, [FakeBackupFolder.token]);
      expect(find.text('Card'), findsOneWidget);
    });

    testWidgets('a picker that fails is told', (tester) async {
      turnedOn();
      folder.failure = const UnknownFailure('no picker');
      await pump(tester);

      await tester.tap(find.text('Folder'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Choose a folder'));
      await tester.pumpAndSettle();

      expect(find.text('Something went wrong. Try again.'), findsOneWidget);
      expect(config().folder!.token, FakeBackupFolder.token);
    });
  });

  group('the password', () {
    Future<void> check(WidgetTester tester, String password) async {
      await tester.enterText(
        find.byKey(const Key('auto-backup-check-password')),
        password,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Check the password'));
      await tester.pumpAndSettle();
    }

    testWidgets('can be checked without a restore', (tester) async {
      turnedOn();
      await pump(tester);
      await tester.tap(find.text('Check the password'));
      await tester.pumpAndSettle();

      await check(tester, 'wrong');
      expect(find.text('This is not the backup password'), findsOneWidget);
      expect(find.text('The password is right'), findsNothing);

      await check(tester, 'password1');
      expect(find.text('The password is right'), findsOneWidget);
      expect(find.text('This is not the backup password'), findsNothing);

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('a key that is gone says so in place of a verdict', (
      tester,
    ) async {
      turnedOn();
      vault.kept = const Err(KeyMissingFailure());
      await pump(tester);
      await tester.tap(find.text('Check the password'));
      await tester.pumpAndSettle();

      await check(tester, 'password1');

      expect(find.textContaining('no longer holds the key'), findsOneWidget);
    });

    testWidgets('is changed for the backups from now on', (tester) async {
      turnedOn();
      await pump(tester);
      await tester.tap(find.text('Change the password'));
      await tester.pumpAndSettle();

      expect(find.textContaining('still open with the old'), findsOneWidget);
      expect(find.text('Choose where the backups go'), findsNothing);
      await typePassword(tester, 'a longer password');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      expect(find.byType(AutoBackupSetupPage), findsNothing);
      expect(find.text('Password changed'), findsOneWidget);
      expect((vault.kept as Ok).value.mark, fakeBackupKey(17).mark);
      // The folder was not asked for again.
      expect(config().folder!.token, FakeBackupFolder.token);
    });

    testWidgets('a new one that cannot be kept is told', (tester) async {
      turnedOn();
      vault.writeFailure = const CryptoFailure('keystore');
      await pump(tester, at: '$autoBackupSetupPath?password=1');

      await typePassword(tester, 'a longer password');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      expect(find.text('Something went wrong. Try again.'), findsOneWidget);
      expect(find.byType(AutoBackupSetupPage), findsOneWidget);
    });
  });

  group('opening the page', () {
    testWidgets('Free with nothing turned on sees the paywall first', (
      tester,
    ) async {
      allowed = false;
      await pump(tester, at: '/');

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('paywall auto_backup'), findsOneWidget);
      await tester.tap(find.text('close'));
      await tester.pumpAndSettle();
      expect(find.byType(AutoBackupPage), findsNothing);

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('buy'));
      await tester.pumpAndSettle();
      expect(find.byType(AutoBackupPage), findsOneWidget);
    });

    testWidgets('backups that are on open it even without Premium', (
      tester,
    ) async {
      allowed = false;
      turnedOn();
      await pump(tester, at: '/');

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.byType(AutoBackupPage), findsOneWidget);
      expect(find.text('Paused because Premium has ended'), findsOneWidget);
    });
  });

  group('the line on the Settings tab', () {
    final l = lookupAppLocalizations(const Locale('en'));
    AutoBackupStatus status({
      bool enabled = true,
      bool paused = false,
      bool allowed = true,
      AutoBackupState state = const AutoBackupState(),
    }) => AutoBackupStatus(
      config: AutoBackupConfig(
        enabled: enabled,
        folder: _card,
        installTag: 'k3x9',
        paused: paused,
      ),
      state: state,
      allowed: allowed,
    );

    test('says what it is while off or unknown', () {
      const off = 'Saves backups by itself to a folder you choose';
      expect(autoBackupSummary(l, null, _now), off);
      expect(autoBackupSummary(l, status(enabled: false), _now), off);
    });

    test('says when the last backup was', () {
      expect(autoBackupSummary(l, status(), _now), 'Last backup: Never');
      expect(
        autoBackupSummary(
          l,
          status(
            state: const AutoBackupState().succeeded(
              at: _now,
              digest: 'a',
              bytes: 1,
              versions: 1,
            ),
          ),
          _now,
        ),
        'Last backup: Today',
      );
    });

    test('says that it stands still', () {
      expect(autoBackupSummary(l, status(paused: true), _now), 'Paused');
      expect(autoBackupSummary(l, status(allowed: false), _now), 'Paused');
      expect(
        autoBackupSummary(
          l,
          status(state: failing(AutoBackupProblem.keyLost)),
          _now,
        ),
        'Not working',
      );
    });
  });
}
