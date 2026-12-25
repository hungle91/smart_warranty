import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/phosphor_icons.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/entitlements/entitlement_service.dart';
import 'package:smart_warranty/core/entitlements/feature_gate.dart';
import 'package:smart_warranty/core/entitlements/providers.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/core/widgets/confetti_burst.dart';
import 'package:smart_warranty/core/widgets/drawn_check.dart';
import 'package:smart_warranty/features/attachments/providers.dart';
import 'package:smart_warranty/features/backup/application/backup_writer.dart';
import 'package:smart_warranty/features/backup/application/finish_backup.dart';
import 'package:smart_warranty/features/backup/domain/auto_backup.dart';
import 'package:smart_warranty/features/backup/domain/backup.dart';
import 'package:smart_warranty/features/backup/presentation/backup_wizard_page.dart';
import 'package:smart_warranty/features/backup/providers.dart';
import 'package:smart_warranty/features/reminders/providers.dart';

import '../../support/golden.dart' show loadAppFonts;
import '../../support/word_breaks.dart';
import '../../support/fakes.dart';
import '../../support/haptics.dart';

final _now = DateTime.utc(2026, 6, 15, 9);

class _Entitlement extends EntitlementNotifier {
  _Entitlement(this.initial);

  final Entitlement initial;

  @override
  Entitlement build() => initial;
}

class _Service implements EntitlementService {
  _Service(this.endedAt);

  final DateTime? endedAt;

  @override
  Future<DateTime?> premiumEndedAt() async => endedAt;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Job implements BackupJob {
  final controller = StreamController<BackupEvent>();
  var cancelled = false;

  @override
  Stream<BackupEvent> get events => controller.stream;

  @override
  Future<void> cancel() async {
    cancelled = true;
    unawaited(controller.close());
  }
}

class _Writer implements BackupWriter {
  final starts = <(String, BackupOptions)>[];
  final jobs = <_Job>[];
  var fullBytes = 180 * 1024 * 1024;
  var thumbBytes = 20 * 1024 * 1024;
  var freeBytes = 30 * 1024;

  @override
  Future<Result<BackupEstimate>> estimate(BackupOptions options) async => Ok(
    BackupEstimate(
      items: 24,
      files: options.includeFiles ? 61 : 0,
      bytes: !options.includeFiles
          ? freeBytes
          : options.thumbnailsOnly
          ? thumbBytes
          : fullBytes,
    ),
  );

  @override
  BackupJob start(String password, BackupOptions options) {
    starts.add((password, options));
    final job = _Job();
    jobs.add(job);
    return job;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Finish implements FinishBackup {
  final results = <Result<String?>>[];
  final finished = <String>[];
  final discarded = <String>[];

  @override
  Future<Result<String?>> call(BackupReady ready) async {
    finished.add(ready.path);
    return results.removeAt(0);
  }

  @override
  Future<void> discard(BackupReady ready) async => discarded.add(ready.path);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Writer writer;
  late _Finish finish;
  late List<String> shared;

  setUp(() {
    writer = _Writer();
    finish = _Finish();
    shared = [];
  });

  Future<void> pump(
    WidgetTester tester, {
    Entitlement entitlement = Entitlement.free,
    DateTime? premiumEndedAt,
    bool autoBackupOn = false,
  }) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => context.push('/backup'),
              child: const Text('open'),
            ),
          ),
        ),
        GoRoute(path: '/backup', builder: (_, _) => const BackupWizardPage()),
        GoRoute(
          path: '/settings/auto-backup',
          builder: (_, _) => const Scaffold(body: Text('automatic')),
        ),
        GoRoute(
          path: '/paywall',
          builder: (_, _) => const Scaffold(body: Text('paywall')),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          backupWriterProvider.overrideWithValue(writer),
          finishBackupProvider.overrideWithValue(finish),
          rescheduleNotificationsProvider.overrideWithValue(() async {}),
          entitlementProvider.overrideWith(() => _Entitlement(entitlement)),
          entitlementServiceProvider.overrideWithValue(
            _Service(premiumEndedAt),
          ),
          clockProvider.overrideWithValue(() => _now),
          settingsStoreProvider.overrideWithValue(
            FakeSettingsStore()
              ..written[backupLastAtKey] = _now
                  .subtract(const Duration(days: 12))
                  .toIso8601String()
              ..written[AutoBackupConfig.enabledKey] = '$autoBackupOn',
          ),
          fileSharerProvider.overrideWithValue(
            (file, {required name, required mimeType}) async =>
                shared.add('${file.path} $name'),
          ),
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
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Finder next() => find.widgetWithText(FilledButton, 'Continue');

  Future<void> toPasswordStep(WidgetTester tester) async {
    await tester.tap(next());
    await tester.pumpAndSettle();
  }

  Future<void> fillPassword(
    WidgetTester tester,
    String password, {
    bool acknowledge = true,
  }) async {
    await tester.enterText(find.byKey(const Key('backup-password')), password);
    await tester.enterText(
      find.byKey(const Key('backup-password-confirm')),
      password,
    );
    if (acknowledge) await tester.tap(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();
  }

  bool nextEnabled(WidgetTester tester) =>
      tester.widget<FilledButton>(next()).onPressed != null;

  testWidgets('Free sees the warning and can still move on', (tester) async {
    await pump(tester);
    expect(find.textContaining('will not include 61 photos'), findsOneWidget);
    expect(find.text('See Premium'), findsOneWidget);
    expect(find.text('24'), findsOneWidget);
    expect(find.text('61'), findsOneWidget);
    expect(find.text('~30'), findsOneWidget);
    expect(find.text('KB'), findsOneWidget);
    expect(find.text('Last backup: 12 days ago'), findsOneWidget);
    await toPasswordStep(tester);
    expect(find.byKey(const Key('backup-password')), findsOneWidget);
  });

  testWidgets('a size with nothing counted says it was not estimated', (
    tester,
  ) async {
    writer.freeBytes = 0;
    await pump(tester);
    expect(find.textContaining('~0'), findsNothing);
    expect(find.text('Not estimated'), findsOneWidget);
  });

  testWidgets('the requirements stay listed and are ticked as they are met', (
    tester,
  ) async {
    await pump(tester);
    await toPasswordStep(tester);
    const length = 'Enter a password of at least 8 characters.';
    const confirm = 'Enter the same password again.';
    const tick = 'Tick the box once you have saved the password.';
    bool met(String text) {
      final row = find.ancestor(
        of: find.text(text),
        matching: find.byType(Row),
      );
      return find
          .descendant(
            of: row.first,
            matching: find.byIcon(AppIcons.checkCircle),
          )
          .evaluate()
          .isNotEmpty;
    }

    for (final t in [length, confirm, tick]) {
      expect(find.text(t), findsOneWidget);
      expect(met(t), isFalse);
    }

    await fillPassword(tester, 'abc', acknowledge: false);
    expect(find.text('Use at least 8 characters'), findsOneWidget);
    expect(met(length), isFalse);

    await fillPassword(tester, 'abcdefgh', acknowledge: false);
    expect(met(length), isTrue);
    expect(met(confirm), isTrue);
    expect(met(tick), isFalse);

    await tester.tap(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();
    expect(met(tick), isTrue);
  });

  testWidgets('See Premium opens the paywall', (tester) async {
    await pump(tester);
    await tester.tap(find.text('See Premium'));
    await tester.pumpAndSettle();
    expect(find.text('paywall'), findsOneWidget);
  });

  testWidgets('Back on the password step returns to the contents', (
    tester,
  ) async {
    await pump(tester);
    await toPasswordStep(tester);
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('What will be backed up?'), findsOneWidget);
  });

  testWidgets('a 7 character password or a missing tick blocks step 3', (
    tester,
  ) async {
    await pump(tester);
    await toPasswordStep(tester);

    await fillPassword(tester, 'abcdefg');
    expect(find.text('Use at least 8 characters'), findsOneWidget);
    expect(nextEnabled(tester), isFalse);

    await fillPassword(tester, 'abcdefgh', acknowledge: false);
    expect(nextEnabled(tester), isTrue);

    await tester.tap(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();
    expect(nextEnabled(tester), isFalse);
    expect(writer.starts, isEmpty);
  });

  testWidgets('the two passwords must match', (tester) async {
    await pump(tester);
    await toPasswordStep(tester);
    await tester.enterText(
      find.byKey(const Key('backup-password')),
      'abcdefghijkl',
    );
    await tester.enterText(
      find.byKey(const Key('backup-password-confirm')),
      'abcdefghijkx',
    );
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match'), findsOneWidget);
    expect(nextEnabled(tester), isFalse);
  });

  testWidgets('Premium that ended 10 days ago still backs up everything', (
    tester,
  ) async {
    await pump(tester, premiumEndedAt: _now.subtract(const Duration(days: 10)));
    expect(find.textContaining('will not include'), findsNothing);
    expect(find.text('~180'), findsOneWidget);
    await toPasswordStep(tester);
    await fillPassword(tester, 'abcdefghijkl');
    await tester.tap(next());
    await tester.pump();
    expect(writer.starts.single.$2.includeFiles, isTrue);
  });

  testWidgets('Premium that ended 40 days ago gets the Free backup', (
    tester,
  ) async {
    await pump(tester, premiumEndedAt: _now.subtract(const Duration(days: 40)));
    expect(find.textContaining('will not include 61 photos'), findsOneWidget);
    await toPasswordStep(tester);
    await fillPassword(tester, 'abcdefghijkl');
    await tester.tap(next());
    await tester.pump();
    expect(writer.starts.single.$2.includeFiles, isFalse);
  });

  testWidgets('Premium can keep thumbnails only and sees the smaller size', (
    tester,
  ) async {
    await pump(tester, entitlement: Entitlement.premium);
    expect(find.text('~180'), findsOneWidget);
    expect(
      find.text('Smaller file, about 20 MB. Receipts stay in full.'),
      findsOneWidget,
    );
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(find.text('~20'), findsOneWidget);
    await toPasswordStep(tester);
    await fillPassword(tester, 'abcdefghijkl');
    await tester.tap(next());
    await tester.pump();
    expect(writer.starts.single.$2.thumbnailsOnly, isTrue);
  });

  testWidgets('over 2 GB warns, and still warns with thumbnails if receipts '
      'keep it large', (tester) async {
    writer
      ..fullBytes = backupSoftLimitBytes + 1
      ..thumbBytes = backupSoftLimitBytes + 1;
    await pump(tester, entitlement: Entitlement.premium);
    expect(find.textContaining('Keep thumbnails only to'), findsOneWidget);

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(find.textContaining('Keep thumbnails only to'), findsNothing);
    expect(find.textContaining('still over 2 GB'), findsOneWidget);
  });

  testWidgets('thumbnails that bring it under 2 GB clear the warning', (
    tester,
  ) async {
    writer.fullBytes = backupSoftLimitBytes + 1;
    await pump(tester, entitlement: Entitlement.premium);
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(find.textContaining('2 GB'), findsNothing);
  });

  Future<void> runToSave(WidgetTester tester) async {
    await toPasswordStep(tester);
    await fillPassword(tester, 'abcdefghijkl');
    await tester.tap(next());
    await tester.pump();
  }

  testWidgets('progress, then the picker, then the done screen', (
    tester,
  ) async {
    finish.results.add(const Ok('content://x'));
    await pump(tester, entitlement: Entitlement.premium);
    await runToSave(tester);
    expect(writer.starts.single.$1, 'abcdefghijkl');
    writer.jobs.single.controller.add(const BackupProgress(2, 4));
    await tester.pump();
    expect(find.text('2 of 4'), findsOneWidget);
    writer.jobs.single.controller.add(
      const BackupReady('/tmp/b.swbackup', bytes: 2 * 1024 * 1024),
    );
    await tester.pumpAndSettle();
    expect(find.text('Backed up 24 items'), findsOneWidget);
    expect(
      find.ancestor(
        of: find.text('Backed up 24 items'),
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.liveRegion == true,
        ),
      ),
      findsWidgets,
    );
    expect(
      find.text(
        'Photos and receipts are in the file, encrypted with your password.',
      ),
      findsOneWidget,
    );
    expect(find.text('b.swbackup'), findsOneWidget);
    expect(find.text('24 items · 61 files · 2 MB'), findsOneWidget);
    expect(find.textContaining('such as Google Drive'), findsOneWidget);
    expect(finish.discarded, isEmpty);

    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();
    expect(shared, ['/tmp/b.swbackup b.swbackup']);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(finish.discarded, ['/tmp/b.swbackup']);
  });

  group('the done screen and automatic backups', () {
    Future<void> toDone(WidgetTester tester) async {
      await runToSave(tester);
      writer.jobs.single.controller.add(
        const BackupReady('/tmp/b.swbackup', bytes: 2 * 1024 * 1024),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('offers them, and opens their page in place of the wizard', (
      tester,
    ) async {
      finish.results.add(const Ok('content://x'));
      await pump(tester, entitlement: Entitlement.premium);
      await toDone(tester);

      await tester.tap(find.text('Turn on automatic backup'));
      await tester.pumpAndSettle();

      expect(find.text('automatic'), findsOneWidget);
      expect(find.byType(BackupWizardPage), findsNothing);
    });

    testWidgets('Free is shown the paywall for them', (tester) async {
      finish.results.add(const Ok('content://x'));
      await pump(tester);
      await toDone(tester);

      await tester.tap(find.text('Turn on automatic backup'));
      await tester.pumpAndSettle();

      expect(find.text('paywall'), findsOneWidget);
    });

    testWidgets('says nothing of them once they are on', (tester) async {
      finish.results.add(const Ok('content://x'));
      await pump(tester, entitlement: Entitlement.premium, autoBackupOn: true);
      await toDone(tester);

      expect(find.text('Backed up 24 items'), findsOneWidget);
      expect(find.text('Turn on automatic backup'), findsNothing);
    });
  });

  testWidgets('a Free backup says the files are not in it', (tester) async {
    finish.results.add(const Ok('content://x'));
    await pump(tester);
    await runToSave(tester);
    writer.jobs.single.controller.add(
      const BackupReady('/tmp/b.swbackup', bytes: 30 * 1024),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('are not in this file'), findsOneWidget);
    expect(find.text('24 items · 30 KB'), findsOneWidget);
    // Leaving files out is what a Free backup is, not a loss.
    expect(find.byType(ConfettiBurst), findsOneWidget);
  });

  testWidgets('the done screen says what could not be read', (tester) async {
    final buzzes = recordHaptics(tester);
    finish.results.add(const Ok('content://x'));
    await pump(tester, entitlement: Entitlement.premium);
    await runToSave(tester);
    buzzes.clear();
    writer.jobs.single.controller.add(
      const BackupReady('/tmp/b.swbackup', skippedFiles: 2, skippedFields: 1),
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('1 field could not be read and was left empty'),
      findsOneWidget,
    );
    expect(
      find.textContaining(
        '2 files could not be read and are not in the backup',
      ),
      findsOneWidget,
    );
    expect(find.byType(ConfettiBurst), findsNothing);
    expect(find.byType(DrawnCheck), findsOneWidget);
    expect(buzzes, isEmpty);
  });

  testWidgets('a clean backup shows no skipped lines', (tester) async {
    final buzzes = recordHaptics(tester);
    finish.results.add(const Ok('content://x'));
    await pump(tester, entitlement: Entitlement.premium);
    await runToSave(tester);
    buzzes.clear();
    writer.jobs.single.controller.add(const BackupReady('/tmp/b.swbackup'));
    await tester.pumpAndSettle();
    expect(find.textContaining('could not be read'), findsNothing);
    expect(find.byType(ConfettiBurst), findsOneWidget);
    expect(find.byType(DrawnCheck), findsOneWidget);
    expect(buzzes, ['HapticFeedbackType.mediumImpact']);
  });

  testWidgets('backing out of the picker keeps the file for another try', (
    tester,
  ) async {
    finish.results
      ..add(const Ok(null))
      ..add(const Ok('content://x'));
    await pump(tester, entitlement: Entitlement.premium);
    await runToSave(tester);
    writer.jobs.single.controller.add(const BackupReady('/tmp/b.swbackup'));
    await tester.pumpAndSettle();
    expect(find.text('Not saved yet'), findsOneWidget);
    expect(finish.discarded, isEmpty);

    await tester.tap(find.text('Choose location'));
    await tester.pumpAndSettle();
    expect(find.text('Backed up 24 items'), findsOneWidget);
    expect(finish.finished, ['/tmp/b.swbackup', '/tmp/b.swbackup']);
  });

  testWidgets('leaving without saving throws the temp file away', (
    tester,
  ) async {
    finish.results.add(const Ok(null));
    await pump(tester, entitlement: Entitlement.premium);
    await runToSave(tester);
    writer.jobs.single.controller.add(const BackupReady('/tmp/b.swbackup'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();
    expect(finish.discarded, ['/tmp/b.swbackup']);
  });

  testWidgets('stopping a running backup asks first and cancels the job', (
    tester,
  ) async {
    await pump(tester, entitlement: Entitlement.premium);
    await runToSave(tester);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Cancel'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Stop the backup?'), findsOneWidget);
    await tester.tap(find.text('Stop'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(writer.jobs.single.cancelled, isTrue);
    expect(find.byKey(const Key('backup-password')), findsOneWidget);
  });

  testWidgets('a failed backup says so and goes back to the password', (
    tester,
  ) async {
    await pump(tester, entitlement: Entitlement.premium);
    await runToSave(tester);
    writer.jobs.single.controller.add(
      const BackupFailed(StorageFullFailure('full')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Not enough free space for the backup.'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('backup-password')), findsOneWidget);
  });

  // Last: the real fonts stay loaded for the rest of the file.
  group('large text', () {
    setUpAll(loadAppFonts);

    testWidgets('no word is split at 360 dp with large text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pump(tester);
      tester.view.physicalSize = const Size(360, 2400);
      tester.view.devicePixelRatio = 1;
      await tester.pumpAndSettle();
      expect(brokenWords(tester, find.byType(Scaffold).last), isEmpty);
    });
  });
}
