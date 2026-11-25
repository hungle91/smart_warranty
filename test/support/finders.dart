import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/core/widgets/form_widgets.dart';

Finder labeledField(String label) =>
    find.byWidgetPredicate((w) => w is LabeledField && w.label == label);

Finder labeledTextField(String label) =>
    find.descendant(of: labeledField(label), matching: find.byType(TextField));
