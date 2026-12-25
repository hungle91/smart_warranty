import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/core/db/app_database.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/backup/domain/auto_backup.dart';
import 'package:smart_warranty/features/backup/providers.dart';
import 'package:smart_warranty/features/settings/application/diagnostics.dart';
import 'package:smart_warranty/features/settings/presentation/diagnostics_page.dart';

void main() {
  setUpAll(() => initializeDateFormatting());

  testWidgets('error times follow the app language', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          diagnosticsProvider.overrideWith(
            (ref) async => Diagnostics(
              scheduledReminders: 0,
              lastSchedulerError: (at: DateTime(2026, 12, 7, 9, 5), type: 'E'),
              lastAppError: null,
              dataBytes: 0,
            ),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('vi'),
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const DiagnosticsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('7/12/2026 9:05'), findsOneWidget);
  });

  testWidgets('what automatic backups fail on has a row of its own', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          diagnosticsProvider.overrideWith(
            (ref) async => Diagnostics(
              scheduledReminders: 0,
              lastSchedulerError: null,
              lastAppError: null,
              autoBackupError: (
                at: DateTime(2026, 12, 7, 9, 5),
                type: 'folderLost, PermissionDeniedFailure',
              ),
              dataBytes: 0,
            ),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const DiagnosticsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Automatic backup error'), findsOneWidget);
    expect(
      find.textContaining('folderLost, PermissionDeniedFailure · '),
      findsOneWidget,
    );
  });

  group('what the page reads of automatic backups', () {
    late AppDatabase db;
    late ProviderContainer container;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      container = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
      );
    });
    tearDown(() async {
      container.dispose();
      await db.close();
    });

    test('nothing while they run well', () async {
      final read = await container.read(diagnosticsProvider.future);

      expect(read.autoBackupError, isNull);
    });

    test('the kind of failure and its start, never its message', () async {
      final since = DateTime.utc(2026, 12, 20, 8);
      await container
          .read(autoBackupStoreProvider)
          .writeState(
            const AutoBackupState().failed(
              at: since,
              problem: AutoBackupProblem.folderLost,
              detail: 'PermissionDeniedFailure: content://tree/primary:Private',
            ),
          );

      final read = await container.read(diagnosticsProvider.future);

      expect(read.autoBackupError!.type, 'folderLost, PermissionDeniedFailure');
      expect(read.autoBackupError!.at.isAtSameMomentAs(since), isTrue);
    });
  });
}
