import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/features/settings/application/diagnostics.dart';
import 'package:smart_warranty/features/settings/presentation/diagnostics_page.dart';

void main() {
  setUpAll(() => initializeDateFormatting());

  testWidgets('error times follow the app language', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          diagnosticsProvider.overrideWith(
            (ref) async => Diagnostics(
              scheduledReminders: 0,
              lastSchedulerError: (at: DateTime(2026, 12, 7, 9, 5), type: 'E'),
              lastAppError: null,
              dataBytes: 0,
            ),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('vi'),
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const DiagnosticsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('7/12/2026 9:05'), findsOneWidget);
  });
}
