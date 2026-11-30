import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/core/widgets/form_widgets.dart';

void main() {
  testWidgets('focusing a date field does not open the picker', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DateField(
            focusNode: focus,
            label: 'Purchase date',
            value: null,
            locale: 'en',
            clearTooltip: 'Clear',
            onChanged: (_) {},
          ),
        ),
      ),
    );

    focus.requestFocus();
    await tester.pumpAndSettle();

    expect(focus.hasFocus, isTrue);
    expect(find.byType(DatePickerDialog), findsNothing);
  });
}
