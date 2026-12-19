import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/shell/app_shell.dart';
import 'package:smart_warranty/app/shell/wiggle_bell.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/app/theme/motion.dart';
import 'package:smart_warranty/app/theme/phosphor_icons.dart';
import 'package:smart_warranty/app/theme/spacing.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/widgets/saved_snack_bar.dart';
import 'package:smart_warranty/features/reminders/providers.dart';

const _paths = ['/', '/b', '/c', '/d'];

Widget _page(String path) => Scaffold(
  body: Builder(
    builder: (context) => ListView(
      padding: withBottomInset(context, const EdgeInsets.all(Space.lg)),
      children: [
        for (var i = 0; i < 40; i++)
          SizedBox(height: 50, child: Text('$path $i')),
      ],
    ),
  ),
  floatingActionButton: FloatingActionButton(
    onPressed: () {},
    child: const Icon(Icons.add),
  ),
);

Future<void> pumpShell(
  WidgetTester tester, {
  Size size = const Size(400, 800),
  double systemInset = 0,
  Brightness brightness = Brightness.light,
  Locale? locale,
  bool reduce = false,
  int attention = 0,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size
    ..padding = FakeViewPadding(bottom: systemInset)
    ..viewPadding = FakeViewPadding(bottom: systemInset);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        reminderBadgeProvider.overrideWithValue(attention),
        initialSettingsProvider.overrideWithValue(const {}),
      ],
      child: MaterialApp.router(
        theme: buildTheme(brightness),
        locale: locale,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
          child: child!,
        ),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: GoRouter(
          routes: [
            StatefulShellRoute(
              builder: (context, state, shell) => AppShell(shell: shell),
              navigatorContainerBuilder: (context, shell, children) =>
                  FadingBranches(index: shell.currentIndex, children: children),
              branches: [
                for (final path in _paths)
                  StatefulShellBranch(
                    routes: [
                      GoRoute(
                        path: path,
                        builder: (context, state) => _page(path),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Rect barRect(WidgetTester tester) => tester.getRect(find.byType(NavigationBar));

/// The drop as painted this frame, with its color.
(RRect, Color) drop(WidgetTester tester) {
  late RRect shape;
  late Color color;
  expect(
    find.byKey(const ValueKey('nav-drop')),
    paints..something((method, arguments) {
      if (method != #drawRRect) return false;
      shape = arguments[0] as RRect;
      color = (arguments[1] as Paint).color;
      return true;
    }),
  );
  return (shape, color);
}

/// The M3 indicator box around [icon], in the bar's coordinates like [drop].
Rect around(WidgetTester tester, IconData icon) => Rect.fromCenter(
  center: tester.getCenter(find.byIcon(icon)) - barRect(tester).topLeft,
  width: 64,
  height: 32,
);

void main() {
  for (final locale in const [Locale('en'), Locale('ar')]) {
    testWidgets('the drop sits behind the selected icon ($locale)', (
      tester,
    ) async {
      await pumpShell(tester, locale: locale);
      expect(drop(tester).$1.outerRect, around(tester, AppIcons.houseFill));
      expect(drop(tester).$1.tlRadius, const Radius.circular(16));

      await tester.tap(find.byIcon(AppIcons.chartBar));
      await tester.pumpAndSettle();
      expect(drop(tester).$1.outerRect, around(tester, AppIcons.chartBarFill));
    });

    testWidgets('the drop stretches towards the new tab ($locale)', (
      tester,
    ) async {
      await pumpShell(tester, locale: locale);
      final from = around(tester, AppIcons.houseFill);
      await tester.tap(find.byIcon(AppIcons.gear));
      await tester.pump();
      await tester.pump(Motion.page ~/ 2);
      final to = around(tester, AppIcons.gearFill);
      final mid = drop(tester).$1.outerRect;
      expect(mid.width, greaterThan(64));
      // No overshoot: it stays between where it left and where it lands.
      expect(mid.left, greaterThanOrEqualTo(from.expandToInclude(to).left));
      expect(mid.right, lessThanOrEqualTo(from.expandToInclude(to).right));

      await tester.pump(Motion.page ~/ 2);
      expect(drop(tester).$1.outerRect, to);
    });
  }

  testWidgets('a tab picked mid-flight is reached from where the drop is', (
    tester,
  ) async {
    await pumpShell(tester);
    await tester.tap(find.byIcon(AppIcons.gear));
    await tester.pump();
    await tester.pump(Motion.page ~/ 2);
    final before = drop(tester).$1.outerRect;
    await tester.tap(find.byIcon(AppIcons.bell));
    await tester.pump();
    expect(drop(tester).$1.outerRect, before);
    await tester.pumpAndSettle();
    expect(drop(tester).$1.outerRect, around(tester, AppIcons.bellFill));
  });

  testWidgets('Reduce motion: the drop jumps and fades in over 100 ms', (
    tester,
  ) async {
    await pumpShell(tester, reduce: true);
    await tester.tap(find.byIcon(AppIcons.gear));
    await tester.pump();
    await tester.pump(Motion.reduced ~/ 2);
    final (shape, color) = drop(tester);
    expect(shape.outerRect, around(tester, AppIcons.gearFill));
    expect(color.a, inExclusiveRange(0, 0.2));

    await tester.pump(Motion.reduced ~/ 2);
    expect(drop(tester).$2.a, closeTo(0.2, 0.001));
  });

  testWidgets('the drop follows the icon at a large text size', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpShell(tester, size: const Size(320, 800));
    expect(drop(tester).$1.outerRect, around(tester, AppIcons.houseFill));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the bar floats 16 dp from the edges, 72 dp tall', (
    tester,
  ) async {
    await pumpShell(tester);
    expect(barRect(tester), const Rect.fromLTRB(16, 712, 384, 784));
  });

  testWidgets('the bar clears the system navigation by 8 dp', (tester) async {
    await pumpShell(tester, systemInset: 48);
    expect(barRect(tester).bottom, 800 - 56);
    expect(barRect(tester).height, 72);
  });

  testWidgets('a gesture inset keeps the bar close to the edge', (
    tester,
  ) async {
    await pumpShell(tester, systemInset: 4);
    expect(barRect(tester).bottom, 800 - 16);
  });

  testWidgets('the Reminders tab reads its count and keeps its drop', (
    tester,
  ) async {
    await pumpShell(tester, attention: 3);
    expect(
      find.bySemanticsLabel(RegExp('3 reminders need attention')),
      findsOneWidget,
    );
    expect(find.text('3'), findsOneWidget);

    await tester.tap(find.byIcon(AppIcons.bell));
    await tester.pumpAndSettle();
    expect(drop(tester).$1.outerRect, around(tester, AppIcons.bellFill));
    final tab = tester.getSemantics(find.byIcon(AppIcons.bellFill));
    expect(tab, isSemantics(isSelected: true, hasTapAction: true));
    expect(
      tab.label,
      allOf(contains('3 reminders need attention'), contains('Reminders')),
    );
  });

  testWidgets('the bell under a badge swings, its count stays upright', (
    tester,
  ) async {
    await pumpShell(tester, attention: 3);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 60));
    final swing = find.byKey(WiggleBell.swingKey);
    expect(tester.widget<Transform>(swing).transform.entry(1, 0), isNot(0));
    expect(find.descendant(of: swing, matching: find.text('3')), findsNothing);
  });

  testWidgets('on a wide screen the bar is as wide as the content', (
    tester,
  ) async {
    await pumpShell(tester, size: const Size(1000, 800));
    expect(barRect(tester).left, 140);
    expect(barRect(tester).width, 720);
  });

  testWidgets('the list runs under the bar and ends above it', (tester) async {
    await pumpShell(tester);
    expect(tester.getRect(find.byType(ListView)).bottom, 800);

    await tester.drag(find.byType(ListView), const Offset(0, -5000));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.text('/ 39')).bottom,
      lessThanOrEqualTo(barRect(tester).top),
    );
  });

  testWidgets('a FAB and a snack bar stay above the bar', (tester) async {
    await pumpShell(tester);
    expect(
      tester.getRect(find.byType(FloatingActionButton)).bottom,
      lessThanOrEqualTo(barRect(tester).top),
    );

    showAppSnackBar(
      ScaffoldMessenger.of(tester.element(find.byType(ListView))),
      'saved',
    );
    await tester.pumpAndSettle();
    final snack = tester.getRect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.byType(Material),
      ),
    );
    expect(snack.bottom, lessThanOrEqualTo(barRect(tester).top));
    expect(snack.left, 16);
    expect(snack.right, 384);
  });

  testWidgets('dark mode sets the bar apart by its color, not a shadow', (
    tester,
  ) async {
    await pumpShell(tester, brightness: Brightness.dark);
    final pill = tester.widget<Material>(
      find
          .ancestor(
            of: find.byType(NavigationBar),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(pill.elevation, 0);
    final page = Theme.of(tester.element(find.byType(NavigationBar)));
    expect(pill.color, isNot(page.colorScheme.surface));
  });
}
