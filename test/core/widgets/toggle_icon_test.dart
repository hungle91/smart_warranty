import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/app/theme/phosphor_icons.dart';
import 'package:smart_warranty/core/widgets/toggle_icon.dart';

void main() {
  Future<void> pumpIt(
    WidgetTester tester,
    IconData icon, {
    bool reduce = false,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: buildTheme(Brightness.light),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
        child: child!,
      ),
      home: Scaffold(body: Center(child: ToggleIcon(icon))),
    ),
  );

  Finder turning(IconData icon) => find.ancestor(
    of: find.byIcon(icon),
    matching: find.byType(RotationTransition),
  );

  testWidgets('a new icon fades in with a turn, then the old one is gone', (
    tester,
  ) async {
    await pumpIt(tester, AppIcons.eye);
    await pumpIt(tester, AppIcons.eyeSlash);
    await tester.pump(const Duration(milliseconds: 40));
    expect(find.byIcon(AppIcons.eye), findsOneWidget);
    expect(find.byIcon(AppIcons.eyeSlash), findsOneWidget);
    final turns = tester
        .widget<RotationTransition>(turning(AppIcons.eyeSlash).first)
        .turns
        .value;
    expect(turns, lessThan(0));
    expect(turning(AppIcons.eye), findsNothing);
    await tester.pumpAndSettle();
    expect(find.byIcon(AppIcons.eye), findsNothing);
    expect(find.byIcon(AppIcons.eyeSlash), findsOneWidget);
  });

  testWidgets('Reduce motion only crossfades, within 100 ms', (tester) async {
    await pumpIt(tester, AppIcons.eye, reduce: true);
    await pumpIt(tester, AppIcons.eyeSlash, reduce: true);
    await tester.pump(const Duration(milliseconds: 40));
    expect(turning(AppIcons.eyeSlash), findsNothing);
    await tester.pump(const Duration(milliseconds: 61));
    expect(find.byIcon(AppIcons.eye), findsNothing);
  });
}
