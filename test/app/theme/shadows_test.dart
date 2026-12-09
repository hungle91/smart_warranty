import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/theme/shadows.dart';

void main() {
  Future<List<List<BoxShadow>?>> read(
    WidgetTester tester,
    Brightness brightness,
  ) async {
    late List<List<BoxShadow>?> out;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: brightness),
        home: Builder(
          builder: (context) {
            out = [Shadows.e1Of(context), Shadows.e2Of(context)];
            return const SizedBox();
          },
        ),
      ),
    );
    return out;
  }

  testWidgets('light returns e1 and e2', (tester) async {
    final out = await read(tester, Brightness.light);
    expect(out[0], Shadows.e1);
    expect(out[1], Shadows.e2);
  });

  testWidgets('dark returns none', (tester) async {
    final out = await read(tester, Brightness.dark);
    expect(out, [null, null]);
  });
}
