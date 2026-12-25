import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/backup/domain/auto_backup.dart';
import 'package:smart_warranty/features/backup/domain/backup_folder.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/reminders/domain/reminder_sync.dart';
import 'package:smart_warranty/features/reminders/providers.dart';
import 'package:smart_warranty/features/settings/application/data_wiper.dart';
import 'package:smart_warranty/features/settings/application/diagnostics.dart';
import 'package:smart_warranty/features/settings/presentation/settings_page.dart';
import 'package:smart_warranty/features/settings/presentation/settings_group.dart';
import 'package:smart_warranty/features/settings/providers.dart';

import '../../support/fakes.dart';

class _NoSync implements ReminderSync {
  @override
  Future<void> syncItem(String itemId) async {}
  @override
  Future<void> syncAll() async {}
  @override
  Future<void> notifyChanged() async {}
}

class _Wiper implements DataWiper {
  _Wiper(this.result);
  bool result;
  int runs = 0;

  @override
  Future<bool> call() async {
    runs++;
    return result;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('vi');
  });

  late _Wiper wiper;
  late int restarts;
  late List<Uri> launched;
  late List<String> legalOpened;
  late bool canLaunch;
  late List<String> shared;

  Future<void> pump(
    WidgetTester tester, {
    String locale = 'en',
    AppFailure? openFailure,
    Map<String, String> stored = const {},
  }) async {
    tester.view.physicalSize = const Size(800, 6000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    wiper = _Wiper(true);
    restarts = 0;
    launched = [];
    legalOpened = [];
    canLaunch = true;
    shared = [];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          initialSettingsProvider.overrideWithValue(const {}),
          openFailureProvider.overrideWithValue(openFailure),
          settingsStoreProvider.overrideWithValue(
            FakeSettingsStore()..written.addAll(stored),
          ),
          reminderSyncProvider.overrideWithValue(_NoSync()),
          dataWiperProvider.overrideWithValue(wiper),
          appRestarterProvider.overrideWithValue(() async => restarts++),
          deviceDetailsProvider.overrideWith(
            (ref) async => (model: 'Acme Phone 9', android: '14 (API 34)'),
          ),
          appVersionProvider.overrideWith((ref) async => '1.2.3 (45)'),
          urlLauncherProvider.overrideWithValue((uri) async {
            launched.add(uri);
            return canLaunch;
          }),
          urlOpenerProvider.overrideWithValue((uri) async => launched.add(uri)),
          legalUrlOpenerProvider.overrideWithValue(
            (uri) async => launched.add(uri),
          ),
          textSharerProvider.overrideWithValue((t) async => shared.add(t)),
        ],
        child: MaterialApp.router(
          locale: Locale(locale),
          theme: buildTheme(Brightness.light),
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const SettingsPage(),
              ),
              GoRoute(
                path: '/legal/:doc',
                builder: (context, state) {
                  legalOpened.add(state.pathParameters['doc']!);
                  return const Scaffold();
                },
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('groups appear in the designed order', (tester) async {
    await pump(tester);
    final headers = [
      'Reminders',
      'Security',
      'Appearance',
      'Backup & transfer',
      'Organize',
      'Support',
      'Legal',
      'Danger zone',
    ];
    var last = -1.0;
    for (final h in headers) {
      final finder = find.text(h);
      expect(finder, findsWidgets, reason: h);
      final y = tester.getTopLeft(finder.first).dy;
      expect(y, greaterThan(last), reason: h);
      last = y;
    }
  });

  testWidgets('Restore purchases sits with Premium, not under Data', (
    tester,
  ) async {
    await pump(tester);
    final restore = find.text('Restore purchases');
    expect(restore, findsOneWidget);
    expect(
      tester.getTopLeft(restore).dy,
      lessThan(tester.getTopLeft(find.text('Reminders').first).dy),
    );
  });

  testWidgets('App Lock carries the PRO badge for Free', (tester) async {
    await pump(tester);
    expect(
      find.descendant(
        of: find.ancestor(
          of: find.text('App Lock'),
          matching: find.byType(SwitchListTile),
        ),
        matching: find.text('PRO'),
      ),
      findsOneWidget,
    );
  });

  SettingsRow tile(WidgetTester tester, String title) =>
      tester.widget<SettingsRow>(
        find.ancestor(of: find.text(title), matching: find.byType(SettingsRow)),
      );

  const dbTiles = [
    'Back up',
    'Automatic backup',
    'Restore',
    'Import CSV',
    'Categories & rooms',
    'Household members',
    'Recently deleted',
  ];

  testWidgets('the transfer rows say what they do, Backup adds its age', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Bring items back from a backup'), findsOneWidget);
    expect(find.text('Add items from a spreadsheet'), findsOneWidget);
    expect(find.text('Save your item list as a spreadsheet'), findsOneWidget);
    expect(find.textContaining('Save your items to a file · '), findsOneWidget);
  });

  testWidgets('automatic backup says what it is while off', (tester) async {
    await pump(tester);

    expect(
      find.text('Saves backups by itself to a folder you choose'),
      findsOneWidget,
    );
  });

  testWidgets('automatic backup says where it stands once on', (tester) async {
    await pump(
      tester,
      stored: {
        ...const AutoBackupConfig(
          enabled: true,
          folder: BackupFolderInfo(
            token: 't',
            name: 'Backups',
            place: BackupPlace.removable,
          ),
          installTag: 'k3x9',
          paused: true,
        ).toMap(),
      },
    );

    expect(find.text('Paused'), findsOneWidget);
    expect(
      find.text('Saves backups by itself to a folder you choose'),
      findsNothing,
    );
  });

  testWidgets('data rows are open normally', (tester) async {
    await pump(tester);
    for (final t in dbTiles) {
      expect(tile(tester, t).enabled, isTrue, reason: t);
    }
  });

  testWidgets(
    'a database that failed to open disables every row that reads or writes data',
    (tester) async {
      await pump(tester, openFailure: const UnknownFailure('db open failed'));
      for (final t in dbTiles) {
        expect(tile(tester, t).enabled, isFalse, reason: t);
      }
      expect(find.text("Can't open your data"), findsNWidgets(dbTiles.length));
    },
  );

  testWidgets('wipe stays disabled until the word matches', (tester) async {
    final haptics = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          haptics.add(call.arguments);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pump(tester);
    await tester.tap(find.text('Delete all data'));
    await tester.pumpAndSettle();
    final button = find.widgetWithText(FilledButton, 'Delete everything');
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'DELET');
    await tester.pump();
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
    await tester.enterText(find.byType(TextField), ' delete ');
    await tester.pump();
    expect(tester.widget<FilledButton>(button).onPressed, isNotNull);
    await tester.tap(button);
    await tester.pump();
    await tester.pump();
    expect(wiper.runs, 1);
    expect(restarts, 1);
    expect(haptics, ['HapticFeedbackType.heavyImpact']);
  });

  testWidgets('the Vietnamese word is XÓA', (tester) async {
    await pump(tester, locale: 'vi');
    await tester.tap(find.text('Xóa toàn bộ dữ liệu'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'xóa');
    await tester.pump();
    final button = find.widgetWithText(FilledButton, 'Xóa tất cả');
    expect(tester.widget<FilledButton>(button).onPressed, isNotNull);
  });

  testWidgets('full-width and zero-width forms of the word are accepted', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text('Delete all data'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'ＤＥLETE​');
    await tester.pump();
    final button = find.widgetWithText(FilledButton, 'Delete everything');
    expect(tester.widget<FilledButton>(button).onPressed, isNotNull);
  });

  testWidgets('a failed wipe shows an error and does not restart', (
    tester,
  ) async {
    await pump(tester);
    wiper.result = false;
    await tester.tap(find.text('Delete all data'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'DELETE');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete everything'));
    await tester.pumpAndSettle();
    expect(find.text('Could not erase everything. Try again.'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Try again'), findsOneWidget);
    expect(restarts, 0);
  });

  testWidgets('a failed wipe cannot be cancelled, only retried or restarted', (
    tester,
  ) async {
    await pump(tester);
    wiper.result = false;
    await tester.tap(find.text('Delete all data'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'DELETE');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete everything'));
    await tester.pumpAndSettle();
    expect(find.text('Cancel'), findsNothing);
    await tester.tap(find.widgetWithText(TextButton, 'Restart app'));
    await tester.pumpAndSettle();
    expect(restarts, 1);
  });

  testWidgets('feedback previews device info and sends mailto', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Send feedback'));
    await tester.pumpAndSettle();
    expect(find.text('Device: Acme Phone 9'), findsOneWidget);
    expect(find.text('Android: 14 (API 34)'), findsOneWidget);
    expect(find.text('App version: 1.2.3 (45)'), findsOneWidget);
    expect(find.text('Language: en'), findsOneWidget);
    expect(launched, isEmpty);
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    final uri = launched.single;
    expect(uri.scheme, 'mailto');
    expect(uri.path, 'support@xocami.com');
    expect(uri.query, contains('Acme%20Phone%209'));
  });

  testWidgets('feedback falls back to copying the address', (tester) async {
    await pump(tester);
    canLaunch = false;
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.tap(find.text('Send feedback'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    expect(copied, 'support@xocami.com');
    expect(find.textContaining('No email app found'), findsOneWidget);
  });

  testWidgets('privacy and terms open inside the app', (tester) async {
    await pump(tester, locale: 'vi');
    await tester.tap(find.text('Chính sách quyền riêng tư'));
    await tester.pumpAndSettle();
    expect(legalOpened, ['privacy']);
    expect(launched, isEmpty);
    GoRouter.of(tester.element(find.byType(Scaffold))).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Điều khoản sử dụng'));
    await tester.pumpAndSettle();
    expect(legalOpened, ['privacy', 'terms']);
  });

  testWidgets('rate opens the store, share sends the Play link', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text('Rate the app'));
    await tester.pump();
    expect(launched.single.scheme, 'market');
    await tester.tap(find.text('Tell a friend'));
    await tester.pump();
    expect(
      shared.single,
      contains(
        'play.google.com/store/apps/details?id=com.xocami.smart_warranty',
      ),
    );
  });
}
