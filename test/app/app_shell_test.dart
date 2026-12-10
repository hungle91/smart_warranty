import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/shell/app_shell.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/app/theme/spacing.dart';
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
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size
    ..padding = FakeViewPadding(bottom: systemInset)
    ..viewPadding = FakeViewPadding(bottom: systemInset);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [reminderBadgeProvider.overrideWithValue(0)],
      child: MaterialApp.router(
        theme: buildTheme(brightness),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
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

void main() {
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

  testWidgets('dark mode lifts the bar with an outline, not a shadow', (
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
    expect((pill.shape! as RoundedRectangleBorder).side.width, 1);
  });
}
