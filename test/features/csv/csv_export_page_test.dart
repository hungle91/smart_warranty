import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/entitlements/feature_gate.dart';
import 'package:smart_warranty/core/entitlements/providers.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/attachments/providers.dart';
import 'package:smart_warranty/features/csv/domain/csv_exporter.dart';
import 'package:smart_warranty/features/csv/presentation/csv_export_page.dart';
import 'package:smart_warranty/features/csv/providers.dart';
import 'package:smart_warranty/features/household/providers.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/reports/providers.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';
import 'package:smart_warranty/features/warranty/domain/warranty_status.dart';

import '../../support/fakes.dart';

class _Exporter implements CsvExporter {
  final delimiters = <String>[];

  @override
  String export(
    List<Item> items, {
    required Map<String, String> categoryNames,
    required Map<String, String> roomNames,
    Map<String, String> memberNames = const {},
    required DateTime today,
    int expiringSoonDays = defaultExpiringSoonDays,
    String delimiter = ',',
  }) {
    delimiters.add(delimiter);
    return 'id\n';
  }
}

class _Entitlement extends EntitlementNotifier {
  _Entitlement(this.value);

  final Entitlement value;

  @override
  Entitlement build() => value;
}

/// The export chain needs real event-loop turns, which `pumpAndSettle`
/// cannot give.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  late _Exporter exporter;
  late Directory dir;
  late List<String> shared;
  late File sharedFile;

  setUp(() {
    exporter = _Exporter();
    dir = Directory.systemTemp.createTempSync('csv_export');
    shared = [];
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Future<void> pump(
    WidgetTester tester, {
    required Entitlement entitlement,
    String open = 'export',
  }) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Consumer(
            builder: (context, ref, _) => Scaffold(
              body: Column(
                children: [
                  TextButton(
                    onPressed: () => openCsvExport(context, ref),
                    child: const Text('export'),
                  ),
                  TextButton(
                    onPressed: () => context.push('/settings/csv-export'),
                    child: const Text('direct'),
                  ),
                ],
              ),
            ),
          ),
          routes: [
            GoRoute(
              path: 'settings/csv-export',
              builder: (_, _) => const CsvExportPage(),
            ),
          ],
        ),
        GoRoute(
          path: '/paywall',
          builder: (context, state) => Scaffold(
            body: Text('paywall:${state.uri.queryParameters['reason']}'),
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          csvExporterProvider.overrideWithValue(exporter),
          reportExportsDirProvider.overrideWithValue(dir),
          itemRepositoryProvider.overrideWithValue(FakeItemRepo()),
          memberRepositoryProvider.overrideWithValue(FakeMemberRepo()),
          classifierRepositoryProvider.overrideWith(
            (ref, kind) => FakeClassifierRepo(),
          ),
          entitlementProvider.overrideWith(() => _Entitlement(entitlement)),
          initialSettingsProvider.overrideWithValue(const {}),
          clockProvider.overrideWithValue(() => DateTime(2026, 6, 15, 9)),
          fileSharerProvider.overrideWithValue((
            file, {
            required name,
            required mimeType,
          }) async {
            sharedFile = file;
            expect(file.existsSync(), isTrue);
            shared.add('$name|$mimeType');
          }),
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
    await tester.tap(find.text(open));
    await tester.pumpAndSettle();
  }

  testWidgets('Free is sent to the csv_export paywall', (tester) async {
    await pump(tester, entitlement: Entitlement.free);
    expect(find.text('paywall:csv_export'), findsOneWidget);
    expect(find.text('Separator'), findsNothing);
  });

  testWidgets('opening the page directly still stops Free at the paywall', (
    tester,
  ) async {
    await pump(tester, entitlement: Entitlement.free, open: 'direct');
    expect(find.text('Separator'), findsOneWidget);
    await tester.tap(find.text('Export').last);
    await _settle(tester);
    expect(find.text('paywall:csv_export'), findsOneWidget);
    expect(exporter.delimiters, isEmpty);
  });

  testWidgets('Premium picks a semicolon and the exporter receives it', (
    tester,
  ) async {
    await pump(tester, entitlement: Entitlement.premium);
    await tester.tap(find.text('Semicolon ( ; )'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Export').last);
    await _settle(tester);
    expect(exporter.delimiters, [';']);
    expect(shared, ['smart-warranty-20260615.csv|text/csv']);
    expect(sharedFile.existsSync(), isFalse);
  });

  testWidgets('the separator defaults to a comma for English', (tester) async {
    await pump(tester, entitlement: Entitlement.premium);
    await tester.tap(find.text('Export').last);
    await _settle(tester);
    expect(exporter.delimiters, [',']);
  });

  testWidgets('a running export says so', (tester) async {
    await pump(tester, entitlement: Entitlement.premium);
    await tester.tap(find.text('Export').last);
    await tester.pump();
    expect(find.text('Exporting…'), findsOneWidget);
    await _settle(tester);
    expect(find.text('Exporting…'), findsNothing);
  });
}
