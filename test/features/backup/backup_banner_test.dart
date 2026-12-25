import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/entitlements/feature_gate.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/backup/domain/auto_backup.dart';
import 'package:smart_warranty/features/backup/domain/backup.dart';
import 'package:smart_warranty/features/backup/domain/backup_folder.dart';
import 'package:smart_warranty/features/backup/domain/backup_reminder.dart';
import 'package:smart_warranty/features/backup/presentation/backup_reminder_banner.dart';
import 'package:smart_warranty/features/backup/providers.dart';
import 'package:smart_warranty/features/entitlements/providers.dart';

import '../../support/fakes.dart';

class _Source implements BackupReminderSource {
  _Source(this.items, this.oldest);

  final int items;
  final DateTime? oldest;

  @override
  Future<LiveItemStats> liveItems() async =>
      LiveItemStats(items: items, oldest: oldest);
}

void main() {
  final now = DateTime.utc(2026, 6, 15, 9);
  late FakeSettingsStore settings;
  var premium = true;

  setUp(() {
    settings = FakeSettingsStore();
    premium = true;
  });

  Future<void> pump(
    WidgetTester tester, {
    int items = 5,
    DateTime? oldest,
    DateTime? clock,
  }) async {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: BackupReminderBanner()),
        ),
        GoRoute(
          path: '/backup',
          builder: (_, _) => const Scaffold(body: Text('wizard')),
        ),
        GoRoute(
          path: '/settings/auto-backup',
          builder: (_, _) => const Scaffold(body: Text('automatic')),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          backupReminderSourceProvider.overrideWithValue(
            _Source(items, oldest ?? now.subtract(const Duration(days: 90))),
          ),
          settingsStoreProvider.overrideWithValue(settings),
          clockProvider.overrideWithValue(() => clock ?? now),
          featureGateProvider.overrideWithValue(
            (feature, {itemId}) async => premium
                ? const Allowed()
                : const Blocked(BlockReason.autoBackup),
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
    await tester.pumpAndSettle();
  }

  void backedUp(int daysAgo) => settings.written[backupLastAtKey] = now
      .subtract(Duration(days: daysAgo))
      .toIso8601String();

  testWidgets('5 items and no backup for 31 days shows the banner', (
    tester,
  ) async {
    backedUp(31);
    await pump(tester);
    expect(find.text('Back up your items'), findsOneWidget);
  });

  testWidgets('4 items do not', (tester) async {
    backedUp(90);
    await pump(tester, items: 4);
    expect(find.text('Back up your items'), findsNothing);
  });

  testWidgets('a backup 10 days ago does not', (tester) async {
    backedUp(10);
    await pump(tester);
    expect(find.text('Back up your items'), findsNothing);
  });

  testWidgets('dismissing hides it for 30 days, then it may return', (
    tester,
  ) async {
    backedUp(31);
    await pump(tester);
    await tester.tap(find.byTooltip('Dismiss'));
    await tester.pumpAndSettle();
    expect(find.text('Back up your items'), findsNothing);
    expect(settings.written[backupBannerDismissedKey], isNotNull);

    await pump(tester, clock: now.add(const Duration(days: 10)));
    expect(find.text('Back up your items'), findsNothing);

    await pump(tester, clock: now.add(const Duration(days: 31)));
    expect(find.text('Back up your items'), findsOneWidget);
  });

  testWidgets('the action opens the backup wizard', (tester) async {
    backedUp(31);
    await pump(tester);
    await tester.tap(find.text('Back up'));
    await tester.pumpAndSettle();
    expect(find.text('wizard'), findsOneWidget);
  });

  group('with automatic backups on', () {
    void automatic({
      BackupPlace place = BackupPlace.removable,
      bool paused = false,
      AutoBackupProblem? problem,
      int failingDays = 0,
    }) => settings.written
      ..addAll(
        AutoBackupConfig(
          enabled: true,
          folder: BackupFolderInfo(token: 't', name: 'Backups', place: place),
          installTag: 'k3x9',
          paused: paused,
        ).toMap(),
      )
      ..addAll(
        problem == null
            ? const {}
            : const AutoBackupState()
                  .failed(
                    at: now.subtract(Duration(days: failingDays)),
                    problem: problem,
                  )
                  .toMap(),
      );

    testWidgets('backups that stand still take the place of the reminder', (
      tester,
    ) async {
      backedUp(31);
      automatic(problem: AutoBackupProblem.folderLost);
      await pump(tester);

      expect(find.text('Automatic backup is not working'), findsOneWidget);
      expect(find.text('Back up your items'), findsNothing);
      expect(find.byTooltip('Dismiss'), findsNothing);

      await tester.tap(find.text('View'));
      await tester.pumpAndSettle();
      expect(find.text('automatic'), findsOneWidget);
    });

    testWidgets('a pause after a key reset is told as one', (tester) async {
      automatic(paused: true);
      await pump(tester);

      expect(
        find.text('Paused after the encryption key was reset'),
        findsOneWidget,
      );
    });

    testWidgets('a failure that may pass is not told before it has lasted', (
      tester,
    ) async {
      automatic(
        problem: AutoBackupProblem.temporary,
        failingDays: autoBackupAlertAfter.inDays - 1,
      );
      await pump(tester);

      expect(find.text('Automatic backup is not working'), findsNothing);
    });

    testWidgets('a failure that has lasted is told', (tester) async {
      automatic(
        problem: AutoBackupProblem.temporary,
        failingDays: autoBackupAlertAfter.inDays,
      );
      await pump(tester);

      expect(find.text('Automatic backup is not working'), findsOneWidget);
    });

    testWidgets('an ended Premium brings the reminder back and no notice', (
      tester,
    ) async {
      premium = false;
      backedUp(31);
      automatic(problem: AutoBackupProblem.folderLost);
      await pump(tester);

      expect(find.text('Automatic backup is not working'), findsNothing);
      expect(find.text('Back up your items'), findsOneWidget);
    });

    testWidgets('a folder on the phone keeps the reminder, in its own words', (
      tester,
    ) async {
      backedUp(31);
      automatic(place: BackupPlace.device);
      await pump(tester);

      expect(find.text('Back up your items'), findsOneWidget);
      expect(
        find.text(
          'Automatic backups are saved on this phone. Save one more backup '
          'somewhere else.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('a folder elsewhere keeps the usual words', (tester) async {
      backedUp(31);
      automatic();
      await pump(tester);

      expect(find.textContaining('It has been over 30 days'), findsOneWidget);
    });
  });
}
