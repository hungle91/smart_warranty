import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/default_currency.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/core/widgets/confetti_burst.dart';
import 'package:smart_warranty/core/widgets/drawn_check.dart';
import 'package:smart_warranty/features/backup/application/backup_reader.dart';
import 'package:smart_warranty/features/backup/application/restore_service.dart';
import 'package:smart_warranty/features/backup/domain/restore.dart';
import 'package:smart_warranty/features/backup/presentation/backup_widgets.dart';
import 'package:smart_warranty/features/backup/presentation/restore_wizard_page.dart';
import 'package:smart_warranty/features/backup/providers.dart';

import 'package:smart_warranty/features/onboarding/presentation/onboarding_page.dart';

import '../../support/fakes.dart';
import '../../support/haptics.dart';

class _Picker implements BackupFilePicker {
  Result<File?> next = Ok(File('/tmp/family.swbackup'));
  var picks = 0;
  final discarded = <String>[];

  @override
  Future<Result<File?>> pick() async {
    picks++;
    return next;
  }

  @override
  Future<void> discard(File file) async => discarded.add(file.path);
}

class _Session extends RestoreSession {
  _Session(RestorePreview preview)
    : super(
        zip: File('/tmp/none.zip'),
        tables: const {},
        usableFiles: const {},
        preview: preview,
      );

  var disposed = false;

  @override
  Future<void> dispose() async => disposed = true;
}

class _Reader implements BackupReader {
  final results = <Result<RestoreSession>>[];
  final passwords = <String>[];

  @override
  Future<Result<RestoreSession>> open(File backup, String password) async {
    passwords.add(password);
    return results.removeAt(0);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Service implements RestoreService {
  final applied = <(RestoreSession, RestoreOptions)>[];
  Result<RestoreSummary> result = const Ok(
    RestoreSummary(added: 18, replaced: 0, skipped: 6, skippedAttachments: 2),
  );

  /// When set, apply reports one of two files and waits for it.
  Completer<void>? halfway;

  @override
  Future<Result<RestoreSummary>> apply(
    RestoreSession session, [
    RestoreOptions options = const RestoreOptions(),
    void Function(int done, int total)? onProgress,
  ]) async {
    applied.add((session, options));
    if (halfway case final h?) {
      onProgress?.call(1, 2);
      await h.future;
    }
    return result;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Result<RestoreSession> _failed(RestoreError e) =>
    Err(ValidationFailure(e.name, [e]));

_Session _session({
  int newItems = 18,
  int existing = 6,
  List<String> missing = const ['a', 'b'],
  bool attachments = true,
  bool thumbs = false,
  int damaged = 0,
}) => _Session(
  RestorePreview(
    newItems: newItems,
    existingItems: existing,
    missingFiles: missing,
    corruptedFiles: const [],
    attachmentsIncluded: attachments,
    hasThumbnails: thumbs,
    damaged: damaged,
  ),
);

void main() {
  late _Picker picker;
  late _Reader reader;
  late _Service service;
  late bool openFailed;
  late FakeSettingsStore store;

  setUp(() {
    store = FakeSettingsStore();
    picker = _Picker();
    reader = _Reader();
    service = _Service();
    openFailed = false;
  });

  Future<void> pump(
    WidgetTester tester, {
    bool fromOnboarding = false,
    Size size = const Size(800, 2400),
    double textScale = 1,
    bool reduceMotion = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => fromOnboarding
              ? const OnboardingPage()
              : Scaffold(
                  body: TextButton(
                    onPressed: () => context.push('/restore'),
                    child: const Text('open'),
                  ),
                ),
        ),
        GoRoute(path: '/restore', builder: (_, _) => const RestoreWizardPage()),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          backupFilePickerProvider.overrideWithValue(picker),
          backupReaderProvider.overrideWithValue(reader),
          restoreServiceProvider.overrideWithValue(service),
          initialSettingsProvider.overrideWithValue(const {}),
          settingsStoreProvider.overrideWithValue(store),
          deviceLocaleProvider.overrideWithValue('en_US'),
          openFailureProvider.overrideWithValue(
            openFailed ? const UnknownFailure('db') : null,
          ),
        ],
        child: MaterialApp.router(
          locale: const Locale('en'),
          theme: buildTheme(Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
              disableAnimations: reduceMotion,
            ),
            child: child!,
          ),
          routerConfig: router,
        ),
      ),
    );
    if (fromOnboarding) {
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Restore a backup'));
    } else {
      await tester.tap(find.text('open'));
    }
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester) async {
    await tester.tap(find.text('Choose file'));
    await tester.pumpAndSettle();
  }

  Future<void> enter(WidgetTester tester, String password) async {
    await tester.enterText(find.byKey(const Key('restore-password')), password);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  testWidgets('a wrong password shows under the field and can be retried', (
    tester,
  ) async {
    reader.results
      ..add(_failed(RestoreError.wrongPassword))
      ..add(Ok(_session()));
    await pump(tester);
    await choose(tester);
    expect(find.textContaining('family.swbackup'), findsOneWidget);

    await enter(tester, 'nope');
    expect(find.text('Wrong password'), findsOneWidget);
    expect(picker.picks, 1);
    expect(picker.discarded, isEmpty);

    await enter(tester, 'right password');
    expect(reader.passwords, ['nope', 'right password']);
    expect(find.text('New items'), findsOneWidget);
  });

  testWidgets('a damaged file says so and goes back to choosing', (
    tester,
  ) async {
    reader.results.add(_failed(RestoreError.corrupted));
    await pump(tester);
    await choose(tester);
    await enter(tester, 'whatever long');
    expect(
      find.text(
        'The backup file is damaged or incomplete. Nothing on this phone was changed.',
      ),
      findsOneWidget,
    );
    expect(find.text('Choose file'), findsOneWidget);
  });

  testWidgets('not a backup and a newer backup get their own messages', (
    tester,
  ) async {
    reader.results
      ..add(_failed(RestoreError.notABackup))
      ..add(_failed(RestoreError.newerVersion));
    await pump(tester);
    await choose(tester);
    await enter(tester, 'whatever long');
    expect(find.text('This is not a Smart Warranty backup.'), findsOneWidget);

    await choose(tester);
    await enter(tester, 'whatever long');
    expect(
      find.textContaining('made by a newer version of the app'),
      findsOneWidget,
    );
  });

  testWidgets('a Free backup says it has no photos or receipts', (
    tester,
  ) async {
    reader.results.add(Ok(_session(attachments: false, missing: const [])));
    await pump(tester);
    await choose(tester);
    await enter(tester, 'whatever long');
    expect(find.text('This backup has no photos or receipts.'), findsOneWidget);
  });

  testWidgets('restoring passes the update option and shows the result', (
    tester,
  ) async {
    final session = _session();
    reader.results.add(Ok(session));
    await pump(tester);
    await choose(tester);
    await enter(tester, 'whatever long');

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Restore'));
    await tester.pumpAndSettle();

    expect(service.applied.single.$1, same(session));
    expect(service.applied.single.$2.replaceIfNewer, isTrue);
    expect(find.text('Restored 18 items'), findsOneWidget);
    expect(find.text('6 items already here were skipped'), findsOneWidget);
    expect(find.text('2 files could not be restored'), findsOneWidget);
    expect(find.textContaining('damaged records'), findsNothing);
    expect(find.byType(ConfettiBurst), findsNothing);
    expect(
      find.descendant(
        of: find.byType(ResultHero),
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.liveRegion == true,
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('each step has a heading for screen readers', (tester) async {
    reader.results.add(Ok(_session()));
    await pump(tester);
    expect(_isHeader(find.text('File')), isTrue);
    await choose(tester);
    expect(_isHeader(find.text('Password')), isTrue);
    await enter(tester, 'whatever long');
    expect(_isHeader(find.text('Review')), isTrue);
  });

  testWidgets('damaged rows are told before and after restoring', (
    tester,
  ) async {
    final buzzes = recordHaptics(tester);
    reader.results.add(Ok(_session(damaged: 3)));
    service.result = const Ok(
      RestoreSummary(
        added: 18,
        replaced: 0,
        skipped: 0,
        skippedAttachments: 0,
        damaged: 3,
      ),
    );
    await pump(tester);
    await choose(tester);
    await enter(tester, 'whatever long');
    expect(find.text('3 damaged records cannot be restored'), findsOneWidget);

    buzzes.clear();
    await tester.tap(find.widgetWithText(FilledButton, 'Restore'));
    await tester.pumpAndSettle();
    expect(find.text('Restored 18 items'), findsOneWidget);
    expect(find.text('3 damaged records cannot be restored'), findsOneWidget);
    expect(find.byType(ConfettiBurst), findsNothing);
    expect(find.byType(DrawnCheck), findsOneWidget);
    expect(buzzes, isEmpty);
  });

  testWidgets('a restore that lost nothing celebrates', (tester) async {
    final buzzes = recordHaptics(tester);
    reader.results.add(Ok(_session()));
    service.result = const Ok(
      RestoreSummary(added: 0, replaced: 2, skipped: 6, skippedAttachments: 0),
    );
    await pump(tester);
    await choose(tester);
    await enter(tester, 'whatever long');
    buzzes.clear();
    await tester.tap(find.widgetWithText(FilledButton, 'Restore'));
    await tester.pumpAndSettle();
    expect(find.byType(ConfettiBurst), findsOneWidget);
    expect(find.byType(DrawnCheck), findsOneWidget);
    expect(buzzes, ['HapticFeedbackType.mediumImpact']);
  });

  testWidgets('with Reduce motion a clean restore draws no confetti', (
    tester,
  ) async {
    reader.results.add(Ok(_session()));
    service.result = const Ok(
      RestoreSummary(added: 3, replaced: 0, skipped: 0, skippedAttachments: 0),
    );
    await pump(tester, reduceMotion: true);
    await choose(tester);
    await enter(tester, 'whatever long');
    await tester.tap(find.widgetWithText(FilledButton, 'Restore'));
    await tester.pump();
    await tester.pump();
    expect(find.byType(ConfettiBurst), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(ConfettiBurst),
        matching: find.byType(CustomPaint),
      ),
      findsNothing,
    );
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('restoring shows how many files are done', (tester) async {
    service.halfway = Completer();
    reader.results.add(Ok(_session()));
    await pump(tester);
    await choose(tester);
    await enter(tester, 'whatever long');
    await tester.tap(find.widgetWithText(FilledButton, 'Restore'));
    await tester.pump();

    expect(find.text('1 of 2'), findsOneWidget);
    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, 0.5);
    expect(_isHeader(find.text('Restoring…')), isTrue);
    expect(
      find.text('Keep the app open until the restore finishes.'),
      findsOneWidget,
    );

    service.halfway!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Restored 18 items'), findsOneWidget);
  });

  testWidgets('a restore on a fresh install finishes onboarding', (
    tester,
  ) async {
    reader.results.add(Ok(_session()));
    await pump(tester);
    await choose(tester);
    await enter(tester, 'whatever long');
    await tester.tap(find.widgetWithText(FilledButton, 'Restore'));
    await tester.pumpAndSettle();
    expect(store.written['onboarding_done'], 'true');
  });

  testWidgets('from onboarding, the result stays until Done, which goes Home', (
    tester,
  ) async {
    reader.results.add(Ok(_session()));
    await pump(tester, fromOnboarding: true);
    await choose(tester);
    await enter(tester, 'whatever long');
    await tester.tap(find.widgetWithText(FilledButton, 'Restore'));
    await tester.pumpAndSettle();
    expect(find.text('Restored 18 items'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Done'));
    await tester.pumpAndSettle();
    expect(find.text('Restored 18 items'), findsNothing);
    expect(store.written['onboarding_done'], 'true');
  });

  testWidgets('a failed restore does not finish onboarding', (tester) async {
    service.result = const Err(UnknownFailure('boom'));
    reader.results.add(Ok(_session()));
    await pump(tester);
    await choose(tester);
    await enter(tester, 'whatever long');
    await tester.tap(find.widgetWithText(FilledButton, 'Restore'));
    await tester.pumpAndSettle();
    expect(store.written['onboarding_done'], isNull);
  });

  testWidgets('a failed restore says nothing changed', (tester) async {
    service.result = const Err(UnknownFailure('boom'));
    reader.results.add(Ok(_session()));
    await pump(tester);
    await choose(tester);
    await enter(tester, 'whatever long');
    await tester.tap(find.widgetWithText(FilledButton, 'Restore'));
    await tester.pumpAndSettle();
    expect(
      find.text('The restore failed. Your data was not changed.'),
      findsOneWidget,
    );
    expect(
      find.ancestor(
        of: find.text('The restore failed. Your data was not changed.'),
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.liveRegion == true,
        ),
      ),
      findsWidgets,
    );
  });

  Future<void> failRestore(WidgetTester tester, AppFailure failure) async {
    service.result = Err(failure);
    reader.results.add(Ok(_session()));
    await pump(tester);
    await choose(tester);
    await enter(tester, 'whatever long');
    await tester.tap(find.widgetWithText(FilledButton, 'Restore'));
    await tester.pumpAndSettle();
  }

  const storageText =
      'Not enough free space to restore. Free up space on this phone, then try again. Your data was not changed.';
  const retryNote =
      'The last restore did not finish. Your data was not changed. Enter the password to try again.';

  group('after a failed restore', () {
    testWidgets('Try again asks for the password again, without restoring', (
      tester,
    ) async {
      await failRestore(tester, const UnknownFailure('boom'));
      expect(find.widgetWithText(OutlinedButton, 'Close'), findsOneWidget);

      reader.results.add(Ok(_session()));
      await tester.tap(find.widgetWithText(FilledButton, 'Try again'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('restore-password')), findsOneWidget);
      expect(find.textContaining('family.swbackup'), findsOneWidget);
      expect(find.text(retryNote), findsOneWidget);
      expect(service.applied, hasLength(1));
      expect(picker.picks, 1);

      await enter(tester, 'whatever long');
      expect(reader.passwords, hasLength(2));
      expect(find.text(retryNote), findsNothing);
      expect(service.applied, hasLength(1));
    });

    testWidgets('Close leaves the wizard', (tester) async {
      await failRestore(tester, const UnknownFailure('boom'));
      await tester.tap(find.widgetWithText(OutlinedButton, 'Close'));
      await tester.pumpAndSettle();
      expect(find.text('open'), findsOneWidget);
    });

    testWidgets('no space says to free some, then Try again', (tester) async {
      await failRestore(tester, const StorageFullFailure('full'));
      expect(find.text(storageText), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Close'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Try again'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('restore-password')), findsOneWidget);
      expect(find.text(storageText), findsOneWidget);
    });

    testWidgets('a damaged backup offers another file instead', (tester) async {
      await failRestore(
        tester,
        const ValidationFailure('corrupted', [RestoreError.corrupted]),
      );
      expect(
        find.text(
          'The backup file is damaged or incomplete. Nothing on this phone was changed.',
        ),
        findsOneWidget,
      );
      expect(find.text('Try again'), findsNothing);
      await tester.tap(find.text('Choose another file'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('restore-password')), findsNothing);
      expect(picker.discarded, ['/tmp/family.swbackup']);
      await choose(tester);
      expect(picker.picks, 2);
      expect(find.byKey(const Key('restore-password')), findsOneWidget);
    });

    testWidgets('a database that did not open only offers Close', (
      tester,
    ) async {
      openFailed = true;
      await failRestore(tester, const UnknownFailure('db'));
      expect(find.text('Try again'), findsNothing);
      expect(find.text('Choose another file'), findsNothing);
      expect(find.text('Close'), findsOneWidget);
    });
  });

  testWidgets('no space while opening keeps the file and the password step', (
    tester,
  ) async {
    reader.results
      ..add(const Err(StorageFullFailure('full')))
      ..add(Ok(_session()));
    await pump(tester);
    await choose(tester);
    await enter(tester, 'whatever long');
    expect(find.byKey(const Key('restore-password')), findsOneWidget);
    expect(find.text(storageText), findsOneWidget);

    await enter(tester, 'whatever long');
    expect(picker.picks, 1);
    expect(find.widgetWithText(FilledButton, 'Restore'), findsOneWidget);
    expect(find.text(storageText), findsNothing);
  });

  testWidgets('leaving at the preview throws the opened backup away', (
    tester,
  ) async {
    final session = _session();
    reader.results.add(Ok(session));
    await pump(tester);
    await choose(tester);
    await enter(tester, 'whatever long');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(session.disposed, isTrue);
    expect(service.applied, isEmpty);
  });

  testWidgets('at 200% text the preview keeps Restore on screen', (
    tester,
  ) async {
    reader.results.add(Ok(_session(damaged: 3, thumbs: true)));
    await pump(tester, size: const Size(400, 700), textScale: 2);
    await choose(tester);
    await enter(tester, 'whatever long');

    final restore = find.widgetWithText(FilledButton, 'Restore');
    expect(restore, findsOneWidget);
    expect(tester.getRect(restore).bottom, lessThanOrEqualTo(700));
    expect(find.widgetWithText(OutlinedButton, 'Back'), findsOneWidget);
  });

  testWidgets('while restoring there is no Back button to press', (
    tester,
  ) async {
    service.halfway = Completer();
    reader.results.add(Ok(_session()));
    await pump(tester);
    await choose(tester);
    await enter(tester, 'whatever long');
    expect(find.byType(BackButton), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Restore'));
    await tester.pump();
    expect(find.byType(BackButton), findsNothing);

    service.halfway!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('the steps and the preview rows are shown', (tester) async {
    reader.results.add(Ok(_session()));
    await pump(tester);
    expect(find.text('Step 1 of 4 · File'), findsOneWidget);
    await choose(tester);
    expect(find.text('Step 2 of 4 · Password'), findsOneWidget);
    await enter(tester, 'whatever long');
    expect(find.text('Step 3 of 4 · Review'), findsOneWidget);
    for (final (label, count) in [
      ('New items', '18'),
      ('Already here', '6'),
      ('Missing or damaged files', '2'),
    ]) {
      final row = find.widgetWithText(ListTile, label);
      expect(
        find.descendant(of: row, matching: find.text(count)),
        findsOneWidget,
      );
    }
    expect(find.text('Kept as they are'), findsOneWidget);
  });

  testWidgets('Back goes one step at a time and drops what that step held', (
    tester,
  ) async {
    final session = _session();
    reader.results.add(Ok(session));
    await pump(tester);
    await choose(tester);
    await enter(tester, 'whatever long');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(session.disposed, isTrue);
    final field = tester.widget<TextField>(
      find.byKey(const Key('restore-password')),
    );
    expect(field.controller!.text, isEmpty);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Choose file'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
  });
}

bool _isHeader(Finder text) => find
    .ancestor(
      of: text,
      matching: find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.header == true,
      ),
    )
    .evaluate()
    .isNotEmpty;
