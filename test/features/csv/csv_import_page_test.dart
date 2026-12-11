import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/core/widgets/count_up.dart';
import 'package:smart_warranty/core/widgets/drawn_check.dart';
import 'package:smart_warranty/core/widgets/empty_state.dart';
import 'package:smart_warranty/core/widgets/form_widgets.dart';
import 'package:smart_warranty/app/theme/phosphor_icons.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/entitlements/feature_gate.dart';
import 'package:smart_warranty/core/entitlements/providers.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/csv/application/csv_import_controller.dart';
import 'package:smart_warranty/features/csv/application/csv_import_service.dart';
import 'package:smart_warranty/features/csv/domain/csv_file_picker.dart';
import 'package:smart_warranty/features/csv/domain/csv_header_map.dart';
import 'package:smart_warranty/features/csv/domain/csv_row_parser.dart';
import 'package:smart_warranty/features/csv/presentation/csv_import_page.dart';
import 'package:smart_warranty/features/csv/providers.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/item_validation.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/taxonomy/domain/classifier.dart';

import '../../support/fakes.dart';
import '../../support/haptics.dart';

class _Picker implements CsvFilePicker {
  _Picker(this.next);

  Result<CsvPicked?> next;

  @override
  Future<Result<CsvPicked?>> pick() async => next;
}

Result<CsvPicked?> _file(String text) =>
    Ok(CsvPicked('home.csv', Uint8List.fromList(utf8.encode(text))));

class _Importer implements CsvImporter {
  _Importer(this.result);

  CsvImportResult result;
  final calls =
      <({CsvMapping? mapping, int? maxItems, String currency, bool dryRun})>[];

  @override
  Future<Result<CsvImportResult>> import(
    CsvAnalysis analysis, {
    CsvMapping? mapping,
    required String fallbackCurrency,
    required String Function(Classifier) displayName,
    int? maxItems,
    bool dryRun = false,
  }) async {
    calls.add((
      mapping: mapping,
      maxItems: maxItems,
      currency: fallbackCurrency,
      dryRun: dryRun,
    ));
    return Ok(result);
  }
}

class _Entitlement extends EntitlementNotifier {
  _Entitlement(this.value);

  final Entitlement value;

  @override
  Entitlement build() => value;

  void upgrade() => state = Entitlement.premium;
}

CsvImportResult _result({
  int imported = 0,
  int duplicates = 0,
  int overLimit = 0,
  List<CsvInvalidRow> invalid = const [],
}) => CsvImportResult(
  imported: imported,
  duplicates: duplicates,
  overLimit: overLimit,
  invalid: invalid,
);

List<Item> _items(int n) => [
  for (var i = 0; i < n; i++) Item(id: 'i$i', name: 'Item $i'),
];

void main() {
  late _Picker picker;
  late _Importer importer;

  setUp(() {
    picker = _Picker(_file('name,price\nTV,100\n'));
    importer = _Importer(_result(imported: 1));
  });

  Future<void> pump(
    WidgetTester tester, {
    Entitlement entitlement = Entitlement.premium,
    int existing = 0,
    List<String> shared = const [],
    GoRouter? custom,
    bool reduceMotion = false,
  }) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router =
        custom ??
        GoRouter(
          initialLocation: '/',
          routes: [
            GoRoute(
              path: '/',
              builder: (context, _) => Scaffold(
                body: TextButton(
                  onPressed: () => context.push('/import'),
                  child: const Text('open'),
                ),
              ),
            ),
            GoRoute(path: '/import', builder: (_, _) => const CsvImportPage()),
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
          csvFilePickerProvider.overrideWithValue(picker),
          csvImporterProvider.overrideWithValue(importer),
          itemRepositoryProvider.overrideWithValue(
            FakeItemRepo(items: _items(existing)),
          ),
          entitlementProvider.overrideWith(() => _Entitlement(entitlement)),
          initialSettingsProvider.overrideWithValue(const {}),
          textSharerProvider.overrideWithValue(
            (text) async => shared.add(text),
          ),
        ],
        child: MaterialApp.router(
          locale: const Locale('en'),
          theme: buildTheme(Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(disableAnimations: reduceMotion),
            child: child!,
          ),
          routerConfig: router,
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester) async {
    // The file is read in a real isolate, which FakeAsync cannot advance.
    final container = ProviderScope.containerOf(
      tester.element(find.byType(CsvImportPage)),
    );
    await tester.runAsync(container.read(csvImportProvider.notifier).pickFile);
    await tester.pumpAndSettle();
  }

  Future<void> tapImport(WidgetTester tester) async {
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
  }

  bool importEnabled(WidgetTester tester) =>
      tester.widget<FilledButton>(find.byType(FilledButton)).enabled;

  ButtonStyleButton saveButton(WidgetTester tester) =>
      tester.widget(find.widgetWithText(FilledButton, 'Save'));

  testWidgets('a column the dictionary cannot place shows in the matcher', (
    tester,
  ) async {
    picker.next = _file('name,Mystery\nTV,x\n');
    await pump(tester);
    await choose(tester);
    expect(find.text('Mystery'), findsOneWidget);
    expect(find.text('Not recognised'), findsOneWidget);
    expect(find.text('home.csv'), findsOneWidget);
    expect(
      find.text('1 row · 2 columns · detected automatically'),
      findsOneWidget,
    );
    expect(find.text('Import 1 row'), findsOneWidget);
  });

  testWidgets('import stays off until a column is matched to Name', (
    tester,
  ) async {
    picker.next = _file('Foo,Bar\nTV,x\n');
    await pump(tester);
    await choose(tester);
    expect(find.text('Match a column to Name to continue'), findsOneWidget);
    expect(importEnabled(tester), isFalse);

    await tester.tap(find.byKey(const Key('csv-col-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Name').last);
    await tester.pumpAndSettle();
    expect(importEnabled(tester), isTrue);

    await tapImport(tester);
    expect(importer.calls.single.mapping!.columns.keys.single.name, 'name');
  });

  testWidgets('matching a field again frees the column that had it', (
    tester,
  ) async {
    picker.next = _file('name,Mystery\nTV,x\n');
    await pump(tester);
    await choose(tester);
    await tester.tap(find.byKey(const Key('csv-col-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Name').last);
    await tester.pumpAndSettle();
    expect(find.text('Match a column to Name to continue'), findsNothing);
    await tester.tap(find.byKey(const Key('csv-col-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip').last);
    await tester.pumpAndSettle();
    await tapImport(tester);
    expect(importer.calls.single.mapping!.columns.values.single, 1);
  });

  testWidgets('the preview reads the first row with content as the import', (
    tester,
  ) async {
    picker.next = _file(
      'name,price,currency,purchase_date,warranty_months\n'
      ',,,,\n'
      'TV,15.5,USD,12/11/2025,24\n'
      'Radio,2,USD,,\n',
    );
    await pump(tester);
    await choose(tester);
    expect(
      find.text('2 rows · 5 columns · detected automatically'),
      findsOneWidget,
    );
    expect(find.text('Import 2 rows'), findsOneWidget);
    expect(find.text('Preview of the first row'), findsOneWidget);
    expect(find.text('Row 3'), findsOneWidget);
    expect(find.text(r'$15.50'), findsOneWidget);
    expect(find.text('11/12/2025'), findsOneWidget);
    expect(find.text('24 months'), findsOneWidget);
    expect(find.text('Radio'), findsNothing);

    await tester.tap(find.byKey(const Key('csv-col-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip').last);
    await tester.pumpAndSettle();
    expect(find.text(r'$15.50'), findsNothing);
  });

  testWidgets('a preview row the import would reject says why', (tester) async {
    picker.next = _file('name,purchase_date\nTV,31/02/2025\n');
    await pump(tester);
    await choose(tester);
    expect(find.text('Date is not valid'), findsOneWidget);
    expect(find.text('31/02/2025'), findsNWidgets(2));
  });

  testWidgets('a file with no data rows stays on the picker with a message', (
    tester,
  ) async {
    picker.next = _file('name,price\n');
    await pump(tester);
    await choose(tester);
    expect(find.text('The file has no data rows.'), findsOneWidget);
    expect(find.text('Choose file'), findsOneWidget);
  });

  testWidgets('a file that is too large says so', (tester) async {
    picker.next = const Err(ValidationFailure(null, [CsvFileError.tooLarge]));
    await pump(tester);
    await choose(tester);
    expect(find.text('The file is larger than 5 MB.'), findsOneWidget);
  });

  testWidgets('a currency named in the price header is passed on', (
    tester,
  ) async {
    picker.next = _file('name,Preis EUR\nTV,5\n');
    await pump(tester);
    await choose(tester);
    await tapImport(tester);
    expect(importer.calls.single.mapping!.headerCurrency, 'EUR');
  });

  testWidgets('skipping the price column drops the currency of its header', (
    tester,
  ) async {
    picker.next = _file('name,Preis EUR\nTV,5\n');
    await pump(tester);
    await choose(tester);
    await tester.tap(find.byKey(const Key('csv-col-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip').last);
    await tester.pumpAndSettle();
    await tapImport(tester);
    expect(importer.calls.single.mapping!.headerCurrency, isNull);
  });

  testWidgets('cancelling the picker clears an earlier error', (tester) async {
    picker.next = _file('name\n');
    await pump(tester);
    await choose(tester);
    expect(find.text('The file has no data rows.'), findsOneWidget);
    picker.next = const Ok(null);
    await choose(tester);
    expect(find.text('The file has no data rows.'), findsNothing);
  });

  testWidgets('the first step says what the file needs', (tester) async {
    await pump(tester);
    expect(find.textContaining('name column is required'), findsOneWidget);
  });

  testWidgets('the first step is an empty-state with the choose button', (
    tester,
  ) async {
    await pump(tester);
    expect(find.byType(EmptyState), findsOneWidget);
    expect(find.byIcon(AppIcons.fileCsv), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Choose file'), findsOneWidget);
  });

  testWidgets('the result step has Save and Done in the docked bar', (
    tester,
  ) async {
    await pump(tester);
    await choose(tester);
    await tapImport(tester);
    expect(
      find.descendant(of: find.byType(PrimaryBar), matching: find.text('Save')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: find.byType(PrimaryBar), matching: find.text('Done')),
      findsOneWidget,
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: find.byType(PrimaryBar), matching: find.text('Save')),
      findsNothing,
    );
    expect(
      find.descendant(of: find.byType(PrimaryBar), matching: find.text('Done')),
      findsOneWidget,
    );
  });

  testWidgets('closing the file dialog is not an error', (tester) async {
    picker.next = const Ok(null);
    await pump(tester);
    await choose(tester);
    expect(find.text('Choose file'), findsOneWidget);
    expect(find.textContaining('could not be read'), findsNothing);
  });

  testWidgets('the result shows the counts and the error rows to share', (
    tester,
  ) async {
    final shared = <String>[];
    importer.result = _result(
      imported: 40,
      duplicates: 5,
      invalid: [
        const CsvInvalidRow(7, [CsvRowError.dateInvalid]),
        const CsvInvalidRow(9, [
          ItemError.nameRequired,
          CsvRowError.priceUnreadable,
        ]),
      ],
    );
    await pump(tester, shared: shared);
    await choose(tester);
    await tapImport(tester);
    for (final (label, count) in [
      ('To be added', '40'),
      ('Duplicates', '5'),
      ('Errors', '2'),
    ]) {
      final row = find.widgetWithText(ListTile, label);
      expect(
        find.descendant(of: row, matching: find.text(count)),
        findsOneWidget,
      );
    }
    expect(find.text('View items'), findsNothing);

    await tester.tap(find.text('View error rows'));
    await tester.pumpAndSettle();
    expect(find.text('Row 7: Date is not valid'), findsOneWidget);
    expect(
      find.text('Row 9: Name is required; Price cannot be read'),
      findsOneWidget,
    );
    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();
    expect(shared.single, contains('Row 7: Date is not valid'));
  });

  testWidgets('Free with 20 items importing 10 adds 5 and offers Premium', (
    tester,
  ) async {
    importer.result = _result(imported: 5, overLimit: 5);
    await pump(tester, entitlement: Entitlement.free, existing: 20);
    await choose(tester);
    await tapImport(tester);
    expect(importer.calls.single.maxItems, 5);
    expect(
      find.descendant(
        of: find.widgetWithText(ListTile, 'To be added'),
        matching: find.text('5'),
      ),
      findsOneWidget,
    );
    expect(find.text('5 more items need Premium'), findsOneWidget);
  });

  testWidgets('Free with a full list previews with nothing to save', (
    tester,
  ) async {
    importer.result = _result(overLimit: 3);
    await pump(tester, entitlement: Entitlement.free, existing: 25);
    await choose(tester);
    await tapImport(tester);
    expect(importer.calls.single.maxItems, 0);
    expect(find.text('3 more items need Premium'), findsOneWidget);
    expect(saveButton(tester).enabled, isFalse);

    final page = tester.element(find.byType(CsvImportPage));
    final entitlement = ProviderScope.containerOf(
      page,
    ).read(entitlementProvider.notifier) as _Entitlement;
    importer.result = _result(imported: 1);
    entitlement.upgrade();
    await tester.pumpAndSettle();
    expect(importer.calls.last.maxItems, isNull);
    expect(saveButton(tester).enabled, isTrue);
  });

  Finder count(String label) => find.descendant(
    of: find.widgetWithText(ListTile, label),
    matching: find.byType(CountUp),
  );

  String countText(WidgetTester tester, String label) => tester
      .widget<Text>(
        find.descendant(of: count(label), matching: find.byType(Text)),
      )
      .data!;

  testWidgets('saving draws a check and counts the result up', (tester) async {
    final buzzes = recordHaptics(tester);
    importer.result = _result(imported: 40, duplicates: 5);
    await pump(tester);
    await choose(tester);
    await tapImport(tester);
    expect(find.byType(DrawnCheck), findsNothing);
    expect(find.byType(CountUp), findsNothing);
    buzzes.clear();

    final semantics = tester.ensureSemantics();
    await tester.tap(find.text('Save'));
    await tester.pump();
    await tester.pump();
    expect(find.byType(DrawnCheck), findsOneWidget);
    expect(countText(tester, 'Added'), isNot('40'));
    expect(
      tester.getSemantics(find.widgetWithText(ListTile, 'Added')),
      isSemantics(label: 'Added\n40', isLiveRegion: true),
    );

    await tester.pumpAndSettle();
    expect(countText(tester, 'Added'), '40');
    expect(countText(tester, 'Duplicates'), '5');
    expect(countText(tester, 'Errors'), '0');
    expect(buzzes, ['HapticFeedbackType.mediumImpact']);
    semantics.dispose();
  });

  testWidgets('with Reduce motion the saved counts show at once', (
    tester,
  ) async {
    importer.result = _result(imported: 40);
    await pump(tester, reduceMotion: true);
    await choose(tester);
    await tapImport(tester);
    await tester.tap(find.text('Save'));
    await tester.pump();
    await tester.pump();
    expect(countText(tester, 'Added'), '40');
  });

  testWidgets('nothing is written until Save', (tester) async {
    await pump(tester);
    await choose(tester);
    await tapImport(tester);
    expect(importer.calls.single.dryRun, isTrue);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(importer.calls.last.dryRun, isFalse);
    expect(find.widgetWithText(ListTile, 'Added'), findsOneWidget);
    expect(find.text('Save'), findsNothing);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.byType(CsvImportPage), findsNothing);
  });

  testWidgets('leaving an unsaved preview asks first', (tester) async {
    await pump(tester);
    await choose(tester);
    await tapImport(tester);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Discard unsaved data?'), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.byType(CsvImportPage), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.byType(CsvImportPage), findsNothing);
    expect(importer.calls.single.dryRun, isTrue);
  });

  testWidgets('Premium has no limit', (tester) async {
    await pump(tester, existing: 30);
    await choose(tester);
    await tapImport(tester);
    expect(importer.calls.single.maxItems, isNull);
    expect(find.textContaining('Premium'), findsNothing);
  });
}
