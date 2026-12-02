import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/app.dart';
import 'package:smart_warranty/app/router.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/items/presentation/item_form_page.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/reminders/presentation/reminders_page.dart';
import 'package:smart_warranty/features/reports/presentation/reports_page.dart';
import 'package:smart_warranty/features/settings/presentation/settings_page.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';

import '../support/attachment_fakes.dart';
import '../support/fakes.dart';
import '../support/reminder_fakes.dart';

void main() {
  Future<GoRouter> pumpApp(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...reminderOverrides(FakeReminderStore()),
          ...FakeAttachmentBackend().overrides,
          itemRepositoryProvider.overrideWithValue(FakeItemRepo()),
          draftStoreProvider.overrideWithValue(FakeDraftStore()),
          initialSettingsProvider.overrideWithValue(const {
            'onboarding_done': 'true',
          }),
          settingsStoreProvider.overrideWithValue(FakeSettingsStore()),
          classifierRepositoryProvider.overrideWith(
            (ref, kind) => FakeClassifierRepo(),
          ),
        ],
        child: const SmartWarrantyApp(),
      ),
    );
    await tester.pumpAndSettle();
    final scope = ProviderScope.containerOf(
      tester.element(find.byType(SmartWarrantyApp)),
    );
    return scope.read(routerProvider);
  }

  double widthOf(WidgetTester tester, Type page) => tester
      .getSize(
        find.descendant(of: find.byType(page), matching: find.byType(Scaffold)),
      )
      .width;

  testWidgets('forms and reading pages stop at 720 dp on a tablet', (
    tester,
  ) async {
    final router = await pumpApp(tester, const Size(1280, 800));

    router.go('/settings');
    await tester.pumpAndSettle();
    expect(widthOf(tester, SettingsPage), 720);
    expect(tester.getSize(find.byType(NavigationBar)).width, 1280);

    router.push('/item/new');
    await tester.pumpAndSettle();
    expect(widthOf(tester, ItemFormPage), 720);
    expect(tester.getCenter(find.byType(ItemFormPage)).dx, 640);
  });

  testWidgets('tab titles line up and Settings has one way in', (tester) async {
    final router = await pumpApp(tester, const Size(400, 800));
    expect(find.byTooltip('Settings'), findsNothing);
    final tops = <String, double>{};
    for (final (path, page, title) in [
      ('/reminders', RemindersPage, 'Reminders'),
      ('/reports', ReportsPage, 'Reports'),
      ('/settings', SettingsPage, 'Settings'),
    ]) {
      router.go(path);
      await tester.pumpAndSettle();
      tops[title] = tester
          .getTopLeft(
            find.descendant(of: find.byType(page), matching: find.text(title)),
          )
          .dy;
    }
    expect(tops.values.toSet(), hasLength(1), reason: '$tops');
  });

  testWidgets('side insets are not padded twice in landscape', (tester) async {
    tester.view.padding = const FakeViewPadding(left: 50);
    final router = await pumpApp(tester, const Size(900, 400));
    router.push('/item/new');
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(ItemFormPage));
    expect(MediaQuery.paddingOf(context).left, 0);
  });

  testWidgets('a phone keeps the full width', (tester) async {
    final router = await pumpApp(tester, const Size(400, 800));
    router.push('/item/new');
    await tester.pumpAndSettle();
    expect(widthOf(tester, ItemFormPage), 400);
  });
}
