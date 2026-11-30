import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/app/theme/phosphor_icons.dart';
import 'package:smart_warranty/core/widgets/app_icon_button.dart';
import 'package:smart_warranty/features/attachments/presentation/attachment_strip.dart';
import 'package:smart_warranty/features/items/presentation/item_detail_widgets.dart';
import 'package:smart_warranty/features/settings/presentation/settings_group.dart';

import '../support/attachment_fakes.dart';

/// Every widget here draws its own InkWell under a Semantics node, so the tap
/// has to be on that node or TalkBack cannot activate it.
void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    bool comfort = false,
    List<Override> overrides = const [],
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: MaterialApp(
          locale: const Locale('en'),
          theme: buildTheme(Brightness.light, comfort: comfort),
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: child),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Matcher activeButton() => isSemantics(isButton: true, hasTapAction: true);

  Matcher disabledButton() => isSemantics(
    isButton: true,
    hasEnabledState: true,
    isEnabled: false,
    hasTapAction: false,
  );

  group('AppIconButton in Comfort View', () {
    testWidgets('an enabled button can be tapped', (tester) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await pump(
        tester,
        AppIconButton(
          label: 'Edit',
          icon: AppIcons.plus,
          onPressed: () => taps++,
        ),
        comfort: true,
      );
      final node = tester.getSemantics(find.bySemanticsLabel('Edit'));
      expect(node, activeButton());
      tester.semantics.tap(find.semantics.byLabel('Edit'));
      expect(taps, 1);
      handle.dispose();
    });

    testWidgets('a disabled button has no tap', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(
        tester,
        const AppIconButton(
          label: 'Edit',
          icon: AppIcons.plus,
          onPressed: null,
        ),
        comfort: true,
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Edit')),
        disabledButton(),
      );
      handle.dispose();
    });
  });

  testWidgets('the add file tile can be tapped', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(
      tester,
      SizedBox.square(dimension: 120, child: AddFileTile(onTap: () {})),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Add a file')),
      activeButton(),
    );
    handle.dispose();
  });

  testWidgets('+ Photo and + Receipt can be tapped', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(
      tester,
      const AttachmentStrip(itemId: null),
      overrides: FakeAttachmentBackend().overrides,
    );
    for (final label in ['+ Photo', '+ Receipt']) {
      expect(tester.getSemantics(find.bySemanticsLabel(label)), activeButton());
    }
    handle.dispose();
  });

  group('SettingsRow', () {
    Widget group({required bool enabled}) => SettingsGroup(
      title: 'Security',
      children: [
        SettingsRow(
          icon: AppIcons.clock,
          title: 'Lock after',
          value: '1 minute',
          enabled: enabled,
          onTap: () {},
        ),
      ],
    );

    testWidgets('an enabled row is a button with a tap', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(tester, group(enabled: true));
      expect(
        tester.getSemantics(find.bySemanticsLabel(RegExp('^Lock after'))),
        activeButton(),
      );
      handle.dispose();
    });

    testWidgets('a disabled row says so itself, not its group title', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pump(tester, group(enabled: false));
      expect(
        tester.getSemantics(find.bySemanticsLabel(RegExp('^Lock after'))),
        disabledButton(),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Security')),
        isSemantics(isHeader: true, isButton: false, hasEnabledState: false),
      );
      handle.dispose();
    });
  });
}
