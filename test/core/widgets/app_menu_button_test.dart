import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/app/theme/comfort.dart';
import 'package:smart_warranty/app/theme/phosphor_icons.dart';
import 'package:smart_warranty/core/widgets/app_icon_button.dart';

void main() {
  late List<String> picked;

  Future<void> pump(WidgetTester tester, {required bool comfort}) async {
    picked = [];
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        theme: buildTheme(Brightness.light, comfort: comfort),
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Center(
            child: AppMenuButton<String>(
              label: 'Actions for Fridge',
              onSelected: picked.add,
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit')),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder button() => find.byType(AppMenuButton<String>);
  Finder icon() => find.byIcon(AppIcons.dotsThreeVertical);

  for (final comfort in [false, true]) {
    group(comfort ? 'Comfort View' : 'standard', () {
      testWidgets('is a button named by its label that opens the menu', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await pump(tester, comfort: comfort);
        final name = comfort ? 'Actions for Fridge' : null;
        expect(
          tester.getSemantics(icon()),
          isSemantics(
            label: name,
            tooltip: comfort ? null : 'Actions for Fridge',
            isButton: true,
            hasTapAction: true,
            hasExpandedState: true,
            isExpanded: false,
          ),
        );

        await tester.tap(button());
        await tester.pumpAndSettle();
        expect(
          tester.getSemantics(icon()),
          isSemantics(isButton: true, hasExpandedState: true, isExpanded: true),
        );

        await tester.tap(find.text('Edit'));
        await tester.pumpAndSettle();
        expect(picked, ['edit']);
        expect(
          tester.getSemantics(icon()),
          isSemantics(
            isButton: true,
            hasExpandedState: true,
            isExpanded: false,
          ),
        );
        handle.dispose();
      });

      testWidgets('shows the short label only in Comfort View', (tester) async {
        await pump(tester, comfort: comfort);
        expect(find.text('Actions'), comfort ? findsOneWidget : findsNothing);
        if (comfort) {
          final size = tester.getSize(button());
          expect(size.width, greaterThanOrEqualTo(comfortTouchTarget));
          expect(size.height, greaterThanOrEqualTo(comfortTouchTarget));
        }
      });
    });
  }

  testWidgets('fits a list row at 360 dp, scale 2.0, Comfort View', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = maxTextScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        theme: buildTheme(Brightness.light, comfort: true),
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ListTile(
            title: const Text('Máy lọc không khí phòng ngủ tầng hai'),
            subtitle: const Text('Mẹ'),
            trailing: AppMenuButton<int>(
              label: 'Thao tác cho máy lọc',
              itemBuilder: (_) => const [
                PopupMenuItem(value: 1, child: Text('Sửa')),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Thao tác'), findsOneWidget);
    expect(
      tester.getSize(find.byType(AppMenuButton<int>)).width,
      greaterThanOrEqualTo(comfortTouchTarget),
    );
  });

  testWidgets('a cancelled menu reports collapsed again', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, comfort: true);
    tester.semantics.tap(find.semantics.byLabel('Actions for Fridge'));
    await tester.pumpAndSettle();
    expect(find.text('Edit'), findsOneWidget);
    await tester.tapAt(Offset.zero);
    await tester.pumpAndSettle();
    expect(picked, isEmpty);
    expect(
      tester.getSemantics(icon()),
      isSemantics(isButton: true, hasExpandedState: true, isExpanded: false),
    );
    handle.dispose();
  });
}
