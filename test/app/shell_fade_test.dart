import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/shell/app_shell.dart';
import 'package:smart_warranty/app/theme/motion.dart';

const _tick = Duration(milliseconds: 1);

late StatefulNavigationShell shell;

Widget _list(String tab) => ListView.builder(
  key: ValueKey(tab),
  itemCount: 100,
  itemBuilder: (context, i) => SizedBox(height: 50, child: Text('$tab $i')),
);

Future<void> pumpShell(WidgetTester tester, {bool reduce = false}) =>
    tester.pumpWidget(
      MaterialApp.router(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
          child: child!,
        ),
        routerConfig: GoRouter(
          routes: [
            StatefulShellRoute(
              builder: (context, state, s) => shell = s,
              navigatorContainerBuilder: (context, s, children) =>
                  FadingBranches(index: s.currentIndex, children: children),
              branches: [
                for (final tab in ['a', 'b'])
                  StatefulShellBranch(
                    routes: [
                      GoRoute(
                        path: tab == 'a' ? '/' : '/$tab',
                        builder: (context, state) => _list(tab),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );

double opacityOf(WidgetTester tester, int branch) => tester
    .widgetList<FadeTransition>(
      find.byWidgetPredicate(
        (w) => w is FadeTransition && w.child is TickerMode,
        skipOffstage: false,
      ),
    )
    .elementAt(branch)
    .opacity
    .value;

void main() {
  testWidgets('first tab shows at once', (tester) async {
    await pumpShell(tester);
    expect(opacityOf(tester, 0), 1);
  });

  testWidgets('new tab fades in over Motion.base', (tester) async {
    await pumpShell(tester);
    shell.goBranch(1);
    await tester.pump();
    await tester.pump();
    expect(opacityOf(tester, 1), lessThan(0.5));
    await tester.pump(Motion.base ~/ 2);
    expect(opacityOf(tester, 1), inExclusiveRange(0, 1));
    await tester.pump(Motion.base ~/ 2 + _tick);
    expect(opacityOf(tester, 1), 1);
    expect(find.text('b 0'), findsOneWidget);
  });

  testWidgets('the tab left is offstage with tickers off', (tester) async {
    await pumpShell(tester);
    shell.goBranch(1);
    await tester.pumpAndSettle();
    expect(find.text('a 0'), findsNothing);
    final left = find.text('a 0', skipOffstage: false);
    expect(left, findsOneWidget);
    expect(TickerMode.valuesOf(tester.element(left)).enabled, isFalse);
  });

  testWidgets('Reduce motion fades in 100 ms', (tester) async {
    await pumpShell(tester, reduce: true);
    shell.goBranch(1);
    await tester.pump();
    await tester.pump();
    expect(opacityOf(tester, 1), lessThan(1));
    await tester.pump(Motion.reduced + _tick);
    expect(opacityOf(tester, 1), 1);
  });

  testWidgets('a tab keeps its scroll position', (tester) async {
    await pumpShell(tester);
    await tester.drag(find.byKey(const ValueKey('a')), const Offset(0, -600));
    await tester.pumpAndSettle();
    final offset = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position
        .pixels;
    expect(offset, greaterThan(0));

    shell.goBranch(1);
    await tester.pumpAndSettle();
    shell.goBranch(0);
    await tester.pumpAndSettle();

    expect(
      tester
          .state<ScrollableState>(
            find.descendant(
              of: find.byKey(const ValueKey('a')),
              matching: find.byType(Scrollable),
            ),
          )
          .position
          .pixels,
      offset,
    );
  });
}
