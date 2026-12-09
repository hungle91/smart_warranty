import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as img;
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/entitlements/feature_gate.dart';
import 'package:smart_warranty/core/entitlements/providers.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/attachments/providers.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/item_query.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/core/widgets/form_widgets.dart';
import 'package:smart_warranty/features/reports/application/report_export_controller.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/reports/domain/cjk_fonts.dart';
import 'package:smart_warranty/features/reports/domain/insurance_report.dart';
import 'package:smart_warranty/features/reports/presentation/report_export_page.dart';
import 'package:smart_warranty/features/reports/providers.dart';
import 'package:smart_warranty/features/taxonomy/domain/classifier.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';

import '../../support/fakes.dart';

class _FakeEntitlement extends EntitlementNotifier {
  _FakeEntitlement(this.initial);

  final Entitlement initial;

  @override
  Entitlement build() => initial;

  void grant() => state = Entitlement.premium;
}

class _FakeJob implements ReportJob {
  final controller = StreamController<ReportEvent>();
  var cancelled = false;

  @override
  Stream<ReportEvent> get events => controller.stream;

  @override
  Future<void> cancel() async {
    cancelled = true;
    await controller.close();
  }
}

class _FakeBuilder implements ReportBuilder {
  static final png = Uint8List.fromList(
    img.encodePng(img.Image(width: 20, height: 28)),
  );

  final previews = <(List<Item>, ReportOptions)>[];
  final starts = <(List<Item>, ReportOptions)>[];
  final jobs = <_FakeJob>[];
  bool failPreview = false;

  @override
  Future<Uint8List?> renderFirstPage(
    List<Item> items,
    ReportOptions options,
    ReportStrings strings,
  ) async {
    previews.add((items, options));
    if (failPreview) throw StateError('render');
    final r = png;
    return r;
  }

  @override
  ReportJob start(
    List<Item> items,
    ReportOptions options,
    ReportStrings strings,
  ) {
    starts.add((items, options));
    return _FakeJob()..also(jobs.add);
  }
}

class _FakeFontStore implements ReportFontStore {
  final on = <FontPack>{};
  final downloads = <FontPack>[];
  var fail = false;
  var cdn = true;

  @override
  bool get canDownload => cdn;

  @override
  Future<bool> has(FontPack pack) async => on.contains(pack);

  @override
  Future<Uint8List?> read(FontPack pack) async =>
      on.contains(pack) ? Uint8List(0) : null;

  @override
  Future<Result<void>> download(
    FontPack pack, {
    void Function(int received)? onProgress,
    Future<void>? cancel,
  }) async {
    downloads.add(pack);
    if (fail) return const Err(UnknownFailure('offline'));
    onProgress?.call(pack.bytes);
    on.add(pack);
    return const Ok(null);
  }
}

extension on _FakeJob {
  void also(void Function(_FakeJob) f) => f(this);
}

Item _item(String name, {String? roomId}) =>
    Item(id: name, name: name, roomId: roomId);

const _rooms = [
  Classifier(
    id: 'r1',
    name: 'Kitchen',
    iconKey: 'x',
    isSystem: false,
    isHidden: false,
    sortOrder: 0,
  ),
];

/// The preview chain needs real event-loop turns, which `pumpAndSettle`
/// cannot give while a spinner animates.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  setUpAll(() => initializeDateFormatting());

  late _FakeBuilder builder;
  late _FakeFontStore fonts;
  late FakeSettingsStore settings;
  late List<(String, String)> shared;
  late Directory tmp;

  setUp(() async {
    builder = _FakeBuilder();
    fonts = _FakeFontStore();
    settings = FakeSettingsStore();
    shared = [];
    tmp = await Directory.systemTemp.createTemp('export_page');
  });
  tearDown(() => tmp.delete(recursive: true));

  Future<void> pump(
    WidgetTester tester, {
    Entitlement entitlement = Entitlement.premium,
    Map<String, String> initialSettings = const {},
    List<Item>? items,
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/export',
      routes: [
        GoRoute(path: '/export', builder: (_, _) => const ReportExportPage()),
        GoRoute(
          path: '/paywall',
          builder: (context, state) => Consumer(
            builder: (context, ref, _) => Scaffold(
              body: Column(
                children: [
                  Text('paywall:${state.uri.queryParameters['reason']}'),
                  TextButton(
                    onPressed: () {
                      (ref.read(
                        entitlementProvider.notifier,
                      ) as _FakeEntitlement).grant();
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
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          reportBuilderProvider.overrideWithValue(builder),
          reportFontStoreProvider.overrideWithValue(fonts),
          itemRepositoryProvider.overrideWithValue(
            FakeItemRepo(
              items:
                  items ?? [_item('A', roomId: 'r1'), _item('B'), _item('C')],
            ),
          ),
          classifierRepositoryProvider.overrideWith(
            (ref, kind) => FakeClassifierRepo(_rooms),
          ),
          entitlementProvider.overrideWith(() => _FakeEntitlement(entitlement)),
          initialSettingsProvider.overrideWithValue(initialSettings),
          settingsStoreProvider.overrideWithValue(settings),
          clockProvider.overrideWithValue(() => DateTime(2026, 6, 15, 9)),
          fileSharerProvider.overrideWithValue((
            file, {
            required name,
            required mimeType,
          }) async {
            shared.add((name, mimeType));
            expect(file.existsSync(), isTrue);
          }),
        ],
        child: MaterialApp.router(
          locale: locale,
          theme: buildTheme(Brightness.light),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await settle(tester);
  }

  Future<void> tapExport(WidgetTester tester) async {
    await tester.tap(find.text('Export & share'));
    await settle(tester);
  }

  group('CJK fonts', () {
    testWidgets('a Chinese name asks for its font, then exports with it', (
      tester,
    ) async {
      await pump(tester, items: [_item('冰箱')]);
      expect(
        find.text(
          'The Simplified Chinese font (10 MB) will be downloaded when you '
          'export.',
        ),
        findsOneWidget,
      );
      expect(builder.previews.last.$2.cjkFonts, isEmpty);

      await tapExport(tester);
      expect(find.text('Download a font?'), findsOneWidget);
      await tester.tap(find.text('Download'));
      await settle(tester);

      expect(fonts.downloads, [FontPack.sc]);
      expect(builder.starts.single.$2.cjkFonts, [FontPack.sc]);
      expect(builder.starts.single.$2.locale, 'en');
    });

    testWidgets('a failed download offers to export without the font', (
      tester,
    ) async {
      fonts.fail = true;
      await pump(tester, items: [_item('冰箱')]);
      await tapExport(tester);
      await tester.tap(find.text('Download'));
      await settle(tester);

      expect(find.text('Font not downloaded'), findsOneWidget);
      await tester.tap(find.text('Export anyway'));
      await settle(tester);
      expect(builder.starts.single.$2.cjkFonts, isEmpty);
    });

    testWidgets('without a CDN it goes straight to exporting without', (
      tester,
    ) async {
      fonts.cdn = false;
      await pump(tester, items: [_item('冰箱')]);
      expect(find.textContaining('will be downloaded'), findsNothing);
      await tapExport(tester);
      expect(find.text('Download a font?'), findsNothing);
      expect(find.text('Font not downloaded'), findsOneWidget);
      await tester.tap(find.text('Export anyway'));
      await settle(tester);
      expect(fonts.downloads, isEmpty);
      expect(builder.starts.single.$2.cjkFonts, isEmpty);
    });

    testWidgets('cancelling the font download does not export', (tester) async {
      await pump(tester, items: [_item('冰箱')]);
      await tapExport(tester);
      await tester.tap(find.text('Cancel'));
      await settle(tester);
      expect(fonts.downloads, isEmpty);
      expect(builder.starts, isEmpty);
    });

    testWidgets('a Japanese report has Japanese labels once its font is here', (
      tester,
    ) async {
      fonts.on.add(FontPack.jp);
      await pump(tester, locale: const Locale('ja'));
      expect(builder.previews.last.$2.locale, 'ja');
      expect(builder.previews.last.$2.cjkFonts, [FontPack.jp]);
    });

    testWidgets('a Japanese report without its font keeps English labels', (
      tester,
    ) async {
      await pump(tester, locale: const Locale('ja'));
      expect(builder.previews.last.$2.locale, 'en');
      expect(builder.previews.last.$2.cjkFonts, isEmpty);
    });
  });

  testWidgets('Free sees the preview, then the paywall on export', (
    tester,
  ) async {
    await pump(tester, entitlement: Entitlement.free);
    expect(builder.previews, isNotEmpty);
    expect(find.byType(Image), findsOneWidget);

    await tapExport(tester);
    await settle(tester);
    expect(find.text('paywall:pdf_report'), findsOneWidget);
    expect(builder.starts, isEmpty);

    await tester.tap(find.text('close'));
    await settle(tester);
    expect(find.byType(Image), findsOneWidget);
    expect(builder.starts, isEmpty);
  });

  testWidgets('a failed preview offers Try again, which renders it', (
    tester,
  ) async {
    builder.failPreview = true;
    await pump(tester);
    expect(find.text('The preview could not be shown'), findsOneWidget);
    expect(find.byType(Image), findsNothing);

    builder.failPreview = false;
    await tester.tap(find.text('Try again'));
    await settle(tester);
    expect(find.text('The preview could not be shown'), findsNothing);
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('buying on the paywall carries on with the export', (
    tester,
  ) async {
    await pump(tester, entitlement: Entitlement.free);
    await tapExport(tester);
    await settle(tester);
    await tester.tap(find.text('buy'));
    await settle(tester);
    expect(builder.starts.length, 1);
  });

  testWidgets('Premium sees progress, then the share sheet, file removed', (
    tester,
  ) async {
    await pump(tester);
    final file = File('${tmp.path}/report.pdf')..writeAsStringSync('pdf');
    await tapExport(tester);
    final job = builder.jobs.single;
    job.controller.add(const ReportProgress(1, 3));
    await tester.pump();
    expect(find.text('Creating PDF… 1/3 items'), findsOneWidget);

    job.controller.add(ReportDone(file.path, 2));
    await job.controller.close();
    await settle(tester);
    await tester.pump(const Duration(milliseconds: 300));
    expect(shared, [('report.pdf', 'application/pdf')]);
    expect(file.existsSync(), isFalse);
    expect(
      find.text('2 images could not be included in the report'),
      findsOneWidget,
    );
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('cancel stops the job and never shares', (tester) async {
    await pump(tester);
    await tapExport(tester);
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    await tester.pump(const Duration(milliseconds: 400));
    expect(builder.jobs.single.cancelled, isTrue);
    expect(shared, isEmpty);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('the status scope offers the items with time left', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Status'));
    await settle(tester);
    await tester.tap(find.byType(DropdownButtonFormField<StatusFilter>));
    await settle(tester);
    await tester.tap(find.text('Plenty of time left').last);
    await tester.pump(const Duration(milliseconds: 500));
    await settle(tester);
    expect(find.text('Plenty of time left'), findsOneWidget);
  });

  bool isHeader(Finder text) => find
      .ancestor(
        of: text,
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.header == true,
        ),
      )
      .evaluate()
      .isNotEmpty;

  testWidgets('the section labels are headings', (tester) async {
    await pump(tester);
    expect(isHeader(find.text('What to include')), isTrue);
    expect(isHeader(find.text('Preview of page 1')), isTrue);
  });

  testWidgets('each scope dropdown has a visible name', (tester) async {
    await pump(tester);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Room'));
    await settle(tester);
    expect(
      find.descendant(
        of: find.byType(LabeledField),
        matching: find.text('Room'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(ChoiceChip, 'Status'));
    await settle(tester);
    expect(
      find.descendant(
        of: find.byType(LabeledField),
        matching: find.text('Status'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('changing scope and options reaches the builder', (tester) async {
    settings.written[reportOwnerNameKey] = 'Lan';
    await pump(tester);
    expect(find.widgetWithText(TextField, 'Lan'), findsOneWidget);
    expect(builder.previews.last.$1.length, 3);

    await tester.tap(find.text('Room'));
    await settle(tester);
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await settle(tester);
    await tester.tap(find.text('Kitchen').last);
    await tester.pump(const Duration(milliseconds: 500));
    await settle(tester);
    expect(builder.previews.last.$1.map((i) => i.name), ['A']);

    await tester.tap(find.text('Include item photos'));
    await tester.tap(find.text('Include receipts in the appendix'));
    await tester.pump(const Duration(milliseconds: 500));
    await settle(tester);
    final o = builder.previews.last.$2;
    expect(o.includePhotos, isFalse);
    expect(o.includeReceipts, isTrue);
    expect(o.maskSerial, isTrue);
    expect(o.ownerName, 'Lan');

    await tapExport(tester);
    final (items, options) = builder.starts.single;
    expect(items.map((i) => i.name), ['A']);
    expect(options.includePhotos, isFalse);
    expect(options.ownerName, 'Lan');
    expect(settings.written[reportOwnerNameKey], 'Lan');
    await builder.jobs.single.cancel();
    await settle(tester);
  });

  testWidgets('the owner name saved by an export is there on reopening', (
    tester,
  ) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'Minh');
    await settle(tester);
    await tapExport(tester);
    await builder.jobs.single.cancel();
    await settle(tester);
    await tester.pumpWidget(const SizedBox());

    await pump(tester);
    expect(find.widgetWithText(TextField, 'Minh'), findsOneWidget);
  });

  testWidgets('cancel before the job exists still stops the export', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text('Export & share'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    await tester.pump(const Duration(milliseconds: 400));
    expect(builder.starts, isEmpty);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('tapping Export twice starts one export', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Export & share'));
    await tester.tap(find.text('Export & share'), warnIfMissed: false);
    await settle(tester);
    expect(builder.starts.length, 1);
    expect(find.byType(AlertDialog), findsOneWidget);
    await builder.jobs.single.cancel();
    await settle(tester);
  });
}
