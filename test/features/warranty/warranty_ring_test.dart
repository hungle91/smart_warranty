import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/features/warranty/presentation/warranty_ring.dart';

void main() {
  Widget ring(int active, {int expired = 0}) => WarrantyRing(
    active: active,
    expiringSoon: 1,
    expired: expired,
    centerText: '',
    caption: '',
    semanticsLabel: 'ring',
  );

  final shown = ValueNotifier<Widget?>(null);
  final theme = buildTheme(Brightness.light);

  Future<void> pumpRing(WidgetTester tester, Widget? child) async {
    shown.value = child;
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: ValueListenableBuilder(
            valueListenable: shown,
            builder: (_, child, _) => child ?? const SizedBox(),
          ),
        ),
      ),
    );
  }

  testWidgets('sweeps when first shown', (tester) async {
    await pumpRing(tester, ring(2));
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('a rebuild with the same numbers does not move', (tester) async {
    await pumpRing(tester, ring(2));
    await tester.pumpAndSettle();
    await pumpRing(tester, ring(2));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('shown again on the same route, it does not replay', (
    tester,
  ) async {
    await pumpRing(tester, ring(2));
    await tester.pumpAndSettle();
    await pumpRing(tester, null);
    await pumpRing(tester, ring(2));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('new numbers slide, also after it was off screen', (
    tester,
  ) async {
    await pumpRing(tester, ring(2));
    await tester.pumpAndSettle();
    await pumpRing(tester, ring(2, expired: 1));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
    await pumpRing(tester, null);
    await pumpRing(tester, ring(3, expired: 1));
    expect(tester.hasRunningAnimations, isTrue);
  });
}
