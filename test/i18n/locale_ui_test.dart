import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:smart_warranty/app/app.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/locale_resolver.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/core/utils/money_format.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/reports/domain/report.dart';
import 'package:smart_warranty/features/reports/providers.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';

import '../support/attachment_fakes.dart';
import '../support/fakes.dart';
import '../support/reminder_fakes.dart';

Future<void> _pump(
  WidgetTester tester,
  String tag, {
  Size size = const Size(360, 800),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...reminderOverrides(FakeReminderStore()),
        itemRepositoryProvider.overrideWithValue(FakeItemRepo()),
        initialSettingsProvider.overrideWithValue({
          'onboarding_done': 'true',
          localeKey: tag,
        }),
        settingsStoreProvider.overrideWithValue(FakeSettingsStore()),
        draftStoreProvider.overrideWithValue(FakeDraftStore()),
        ...FakeAttachmentBackend().overrides,
        reportProvider.overrideWith(
          (ref) => Stream.value(
            const ReportSnapshot(
              itemCount: 0,
              activeCount: 0,
              totals: [],
              months: [],
            ),
          ),
        ),
        classifierRepositoryProvider.overrideWith(
          (ref, kind) => FakeClassifierRepo(),
        ),
      ],
      child: const SmartWarrantyApp(),
    ),
  );
  await tester.pumpAndSettle();
}

BuildContext _ctx(WidgetTester tester) =>
    tester.element(find.byType(Scaffold).first);

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
  });

  testWidgets('choosing de changes the Home strings and the date format', (
    tester,
  ) async {
    await _pump(tester, 'de');
    final de = lookupAppLocalizations(const Locale('de'));
    final en = lookupAppLocalizations(const Locale('en'));
    expect(de.emptyHomeTitle, isNot(en.emptyHomeTitle));
    expect(find.text(de.emptyHomeTitle), findsOneWidget);
    expect(formatDate(DateTime(2026, 3, 5), 'de'), '5.3.2026');
  });

  testWidgets('choosing ar makes the layout right-to-left', (tester) async {
    await _pump(tester, 'ar');
    expect(Directionality.of(_ctx(tester)), TextDirection.rtl);
    expect(Localizations.localeOf(_ctx(tester)).languageCode, 'ar');
  });

  testWidgets('choosing zh_TW keeps the Traditional variant', (tester) async {
    await _pump(tester, 'zh_TW');
    final locale = Localizations.localeOf(_ctx(tester));
    expect(localeTag(locale), 'zh_TW');
  });

  for (final tag in ['de', 'ru', 'ms', 'fr', 'ar']) {
    testWidgets('long $tag text fits at 360 dp on the main screens', (
      tester,
    ) async {
      await _pump(tester, tag);
      final router = GoRouter.of(_ctx(tester));
      for (final path in [
        '/',
        '/reminders',
        '/reports',
        '/settings',
        '/item/new',
        '/paywall?reason=items_limit',
      ]) {
        router.go(path);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$tag $path');
      }
    });
  }
}
