import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/backup/application/backup_reader.dart';
import 'package:smart_warranty/features/backup/application/restore_service.dart';
import 'package:smart_warranty/features/backup/domain/restore.dart';
import 'package:smart_warranty/features/backup/presentation/restore_wizard_page.dart';
import 'package:smart_warranty/features/backup/providers.dart';

class _Picker implements BackupFilePicker {
  Result<File?> next = Ok(File('/tmp/family.swbackup'));
  var picks = 0;

  @override
  Future<Result<File?>> pick() async {
    picks++;
    return next;
  }
}

class _Session extends RestoreSession {
  _Session(RestorePreview preview)
    : super(
        zip: File('/tmp/none.zip'),
        tables: const {},
        usableFiles: const {},
        thumbnailsOnly: false,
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
}) => _Session(
  RestorePreview(
    newItems: newItems,
    existingItems: existing,
    missingFiles: missing,
    corruptedFiles: const [],
    attachmentsIncluded: attachments,
    thumbnailsOnly: thumbs,
  ),
);

void main() {
  late _Picker picker;
  late _Reader reader;
  late _Service service;

  setUp(() {
    picker = _Picker();
    reader = _Reader();
    service = _Service();
  });

  Future<void> pump(WidgetTester tester) async {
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

    await enter(tester, 'right password');
    expect(reader.passwords, ['nope', 'right password']);
    expect(
      find.text('18 new items · 6 already here (skipped) · 2 photos missing'),
      findsOneWidget,
    );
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

    service.halfway!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Restored 18 items'), findsOneWidget);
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
}
