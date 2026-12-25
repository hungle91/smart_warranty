import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/app/theme/phosphor_icons.dart';
import 'package:smart_warranty/core/widgets/app_icon_button.dart';

import '../../support/golden.dart';
import '../../support/screens.dart';

void main() {
  setUpAll(setUpGoldens);

  test('secondary text is at least 14 sp; 12 sp is left for badges', () {
    final text = buildTheme(Brightness.light).textTheme;
    expect(text.bodySmall!.fontSize, 14);
    expect(text.labelSmall!.fontSize, 12);
  });

  final screens = <String, Widget Function()>{
    'item form': itemFormScreen,
    'reminder form': () => reminderFormScreen(now: DateTime(2026, 6, 15, 9)),
    'csv import': csvImportScreen,
    'paywall': paywallScreen,
    'lock screen': lockScreen,
    'automatic backup': autoBackupScreen,
  };

  for (final scale in [1.0, 1.3, 1.5, 2.0]) {
    for (final MapEntry(key: name, value: build) in screens.entries) {
      testWidgets('$name does not overflow at 360 dp, scale $scale', (
        tester,
      ) async {
        useGoldenSurface(tester, size: const Size(360, 800));
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pumpWidget(build());
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          MediaQuery.textScalerOf(tester.element(find.byType(Scaffold).first))
              .scale(10),
          10 * scale,
        );
      });
    }
  }

  for (final scale in [1.0, 1.3, 1.5, 2.0]) {
    testWidgets('comfort app bar action fits at scale $scale', (tester) async {
      useGoldenSurface(tester, size: const Size(360, 800));
      await tester.pumpWidget(
        goldenApp(
          comfort: true,
          textScale: scale,
          locale: const Locale('en'),
          home: Scaffold(
            appBar: AppBar(
              actions: [
                AppIconButton(
                  icon: AppIcons.x,
                  label: 'Close',
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
