import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/widgets/step_progress.dart';

void main() {
  testWidgets('announces the step without onStep', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        theme: buildTheme(Brightness.light),
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: StepProgress(current: 2, total: 3, label: 'Password'),
        ),
      ),
    );
    final node = tester.getSemantics(find.byType(StepProgress));
    expect(node.label, contains('Password'));
    expect(node.flagsCollection.isLiveRegion, isTrue);
    handle.dispose();
  });
}
