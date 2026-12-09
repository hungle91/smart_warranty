import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/theme/comfort.dart';

class _SmallSizesGrow extends TextScaler {
  const _SmallSizesGrow();

  @override
  double scale(double fontSize) =>
      fontSize < 10 ? fontSize * 2 : fontSize * 1.2;

  @override
  double get textScaleFactor => 1.2;
}

void main() {
  Future<bool> atLeast(WidgetTester tester, TextScaler scaler) async {
    late bool result;
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(textScaler: scaler),
        child: Builder(
          builder: (context) {
            result = textScaleAtLeast(context, comfortTextFactor);
            return const SizedBox();
          },
        ),
      ),
    );
    return result;
  }

  testWidgets('reaches the threshold', (tester) async {
    expect(await atLeast(tester, const TextScaler.linear(1.3)), isTrue);
    expect(await atLeast(tester, const TextScaler.linear(2.0)), isTrue);
    expect(await atLeast(tester, const TextScaler.linear(1.0)), isFalse);
  });

  testWidgets('absorbs the float Android reports for 130%', (tester) async {
    expect(await atLeast(tester, const TextScaler.linear(1.2999999)), isTrue);
  });

  testWidgets('measures at body size, not at 1 sp', (tester) async {
    expect(await atLeast(tester, const _SmallSizesGrow()), isFalse);
  });
}
