import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/core/widgets/saved_snack_bar.dart';

void main() {
  late ScaffoldMessengerState messenger;

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) {
            messenger = ScaffoldMessenger.of(context);
            return const SizedBox();
          },
        ),
      ),
    ),
  );

  SnackBar current(WidgetTester tester) =>
      tester.widget<SnackBar>(find.byType(SnackBar));

  testWidgets('a new snack bar replaces the one on screen', (tester) async {
    await pump(tester);
    showAppSnackBar(messenger, 'first');
    await tester.pump();
    showAppSnackBar(messenger, 'second');
    await tester.pumpAndSettle();
    expect(find.text('first'), findsNothing);
    expect(find.text('second'), findsOneWidget);
  });

  testWidgets('with an action it stays 5 s and is not persistent', (
    tester,
  ) async {
    await pump(tester);
    showAppSnackBar(
      messenger,
      'failed',
      action: SnackBarAction(label: 'Retry', onPressed: () {}),
    );
    await tester.pump();
    final bar = current(tester);
    expect(bar.duration, const Duration(seconds: 5));
    expect(bar.persist, isFalse);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('without an action it keeps the default duration', (
    tester,
  ) async {
    await pump(tester);
    showAppSnackBar(messenger, 'plain');
    await tester.pump();
    expect(current(tester).duration, const Duration(milliseconds: 4000));
  });

  testWidgets('saved snack bar joins its lines', (tester) async {
    await pump(tester);
    showSavedSnackBar(messenger, ['Saved', null, 'Next: Jan 1']);
    await tester.pump();
    expect(find.text('Saved\nNext: Jan 1'), findsOneWidget);
  });
}
