import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/app/app.dart';

void main() {
  testWidgets('app boots to Home', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: SmartWarrantyApp()));
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsWidgets);
  });
}
