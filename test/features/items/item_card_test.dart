import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/semantics.dart' show SemanticsAction;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/app/theme/phosphor_icons.dart';
import 'package:smart_warranty/app/theme/status_colors.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/domain/warranty_period.dart';
import 'package:smart_warranty/features/items/presentation/item_card.dart';
import 'package:smart_warranty/features/warranty/domain/warranty_status.dart';

import '../../support/golden.dart';

final today = DateTime.utc(2026, 6, 15);

typedef Case = ({
  String name,
  DateTime? end,
  WarrantyStatus status,
  IconData icon,
  String label,
  String remaining,
});

final cases = <Case>[
  (
    name: 'active',
    end: DateTime.utc(2028, 6, 15),
    status: WarrantyStatus.active,
    icon: AppIcons.shieldCheck,
    label: 'Còn bảo hành',
    remaining: 'Còn 2 năm',
  ),
  (
    name: 'expiring soon',
    end: DateTime.utc(2026, 6, 27),
    status: WarrantyStatus.expiringSoon,
    icon: AppIcons.clock,
    label: 'Sắp hết',
    remaining: 'Còn 12 ngày',
  ),
  (
    name: 'expired',
    end: DateTime.utc(2026, 3, 10),
    status: WarrantyStatus.expired,
    icon: AppIcons.shieldSlash,
    label: 'Đã hết',
    remaining: 'Hết hạn 3 tháng trước',
  ),
  (
    name: 'no warranty',
    end: null,
    status: WarrantyStatus.none,
    icon: AppIcons.question,
    label: 'Chưa có thông tin',
    remaining: 'Chưa có thông tin bảo hành',
  ),
];

void main() {
  setUpAll(() => initializeDateFormatting());

  Future<void> pumpCard(
    WidgetTester tester,
    Case c, {
    required Brightness brightness,
    double textScale = 1,
    bool comfort = false,
    String? roomName = 'Bếp',
    ValueChanged<ItemAction>? onAction,
  }) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final item = Item(
      id: 'i1',
      name: 'Tủ lạnh',
      brand: 'LG',
      warranty: c.end == null ? null : WarrantyUntil(c.end!),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(brightness, comfort: comfort),
        locale: const Locale('vi'),
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(
          body: ItemCard(
            item: item,
            roomName: roomName,
            categoryIconKey: null,
            info: warrantyInfoOf(item.warrantyEnd, today),
            onTap: () {},
            onAction: onAction ?? (_) {},
          ),
        ),
      ),
    );
  }

  for (final brightness in Brightness.values) {
    for (final c in cases) {
      testWidgets(
        '${c.name} (${brightness.name}) shows icon, label and time left',
        (tester) async {
          final handle = tester.ensureSemantics();
          await pumpCard(tester, c, brightness: brightness);
          expect(find.text(c.remaining), findsOneWidget);
          expect(
            find.byWidgetPredicate((w) => w is Icon && w.icon == c.icon),
            findsOneWidget,
          );
          expect(
            find.bySemanticsLabel(
              'Tủ lạnh, LG, Bếp, ${c.label}, ${c.remaining}',
            ),
            findsOneWidget,
          );
          final node = tester.getSemantics(
            find.bySemanticsLabel(
              'Tủ lạnh, LG, Bếp, ${c.label}, ${c.remaining}',
            ),
          );
          expect(node.flagsCollection.isButton, isTrue);
          expect(
            node.getSemanticsData().hasAction(SemanticsAction.tap),
            isTrue,
          );
          handle.dispose();
        },
      );
    }
  }

  group('Comfort View', () {
    final c = cases[1];

    testWidgets('keeps the room on its own line and drops the brand', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpCard(tester, c, brightness: Brightness.light, comfort: true);
      expect(find.textContaining('LG'), findsNothing);
      expect(
        tester.getTopLeft(find.text('Bếp')).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(find.text(c.remaining)).dy),
      );
      expect(
        find.bySemanticsLabel('Tủ lạnh, Bếp, ${c.label}, ${c.remaining}'),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('an item without a room shows no brand in its place', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpCard(
        tester,
        c,
        brightness: Brightness.light,
        comfort: true,
        roomName: null,
      );
      expect(find.textContaining('LG'), findsNothing);
      expect(
        find.bySemanticsLabel('Tủ lạnh, ${c.label}, ${c.remaining}'),
        findsOneWidget,
      );
      handle.dispose();
    });
  });

  testWidgets('the badge takes its colours from the theme', (tester) async {
    await pumpCard(tester, cases[2], brightness: Brightness.dark);
    final decorated = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(ItemCard),
        matching: find.byWidgetPredicate(
          (w) =>
              w is DecoratedBox &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).color ==
                  StatusColors.dark.expired.bg,
        ),
      ),
    );
    expect(decorated, isNotNull);
  });

  testWidgets('big text still shows the badge and the time left', (
    tester,
  ) async {
    await pumpCard(
      tester,
      cases[1],
      brightness: Brightness.light,
      textScale: 2,
    );
    expect(find.byIcon(AppIcons.clock), findsOneWidget);
    expect(find.text('Còn 12 ngày'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the card stands out from the page in dark mode', (tester) async {
    await pumpCard(tester, cases[0], brightness: Brightness.dark);
    final material = tester.widget<Material>(
      find.descendant(of: find.byType(Card), matching: find.byType(Material)),
    );
    final scheme = buildTheme(Brightness.dark).colorScheme;
    expect(material.color, scheme.surfaceContainerLowest);
    expect(material.color, isNot(scheme.surface));
  });

  testWidgets('a long press offers edit and delete', (tester) async {
    final picked = <ItemAction>[];
    await pumpCard(
      tester,
      cases[0],
      brightness: Brightness.light,
      onAction: picked.add,
    );
    await tester.longPress(find.byType(ItemCard));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa'));
    await tester.pumpAndSettle();
    expect(picked, [ItemAction.delete]);
  });

  group('at 360 dp (#91)', () {
    const names = longItemNames;
    const longAgo = 'Hết hạn 2 năm 5 tháng trước';

    // Widths only mean something with the real font, not the test blocks.
    setUpAll(loadAppFonts);

    Future<void> pumpNarrow(
      WidgetTester tester,
      String name, {
      required double textScale,
      bool comfort = false,
    }) async {
      useGoldenSurface(tester, size: const Size(360, 1600));
      final item = Item(
        id: 'i1',
        name: name,
        brand: 'Panasonic',
        warranty: WarrantyUntil(DateTime.utc(2024, 1, 10)),
      );
      await tester.pumpWidget(
        goldenApp(
          textScale: textScale,
          comfort: comfort,
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ItemCard(
                item: item,
                roomName: 'Phòng khách',
                categoryIconKey: null,
                info: warrantyInfoOf(item.warrantyEnd, today),
                onTap: () {},
                onAction: (_) {},
              ),
            ),
          ),
        ),
      );
    }

    bool cut(WidgetTester tester, String text) =>
        tester.renderObject<RenderParagraph>(find.text(text)).didExceedMaxLines;

    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets('x$scale: the time left is never cut', (tester) async {
        for (final name in names) {
          await pumpNarrow(tester, name, textScale: scale);
          expect(tester.takeException(), isNull);
          expect(cut(tester, longAgo), isFalse, reason: name);
        }
      });
    }

    // At 200% a long name may still run past its 3 lines.
    for (final scale in [1.0, 1.3]) {
      testWidgets('x$scale: names fit without being cut', (tester) async {
        for (final name in names) {
          await pumpNarrow(tester, name, textScale: scale);
          expect(cut(tester, name), isFalse, reason: name);
        }
      });
    }

    testWidgets('x2.0: a name gets 3 lines', (tester) async {
      await pumpNarrow(tester, names[3], textScale: 2);
      expect(tester.widget<Text>(find.text(names[3])).maxLines, 3);
    });

    testWidgets('Comfort View cuts neither the name nor the time left', (
      tester,
    ) async {
      await pumpNarrow(tester, names.first, textScale: 1, comfort: true);
      expect(tester.takeException(), isNull);
      expect(cut(tester, names.first), isFalse);
      expect(cut(tester, longAgo), isFalse);
    });
  });

  testWidgets('TalkBack reaches edit and delete as custom actions', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final picked = <ItemAction>[];
    await pumpCard(
      tester,
      cases[0],
      brightness: Brightness.light,
      onAction: picked.add,
    );
    final data = tester
        .getSemantics(find.bySemanticsLabel(RegExp('^Tủ lạnh')))
        .getSemanticsData();
    expect(data.customSemanticsActionIds, hasLength(2));
    expect(data.hasAction(SemanticsAction.customAction), isTrue);
    handle.dispose();
  });
}
