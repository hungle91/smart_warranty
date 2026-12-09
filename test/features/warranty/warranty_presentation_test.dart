import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/app/theme/phosphor_icons.dart';
import 'package:smart_warranty/app/theme/status_colors.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/warranty/domain/remaining_time.dart';
import 'package:smart_warranty/features/warranty/domain/warranty_status.dart';
import 'package:smart_warranty/features/warranty/presentation/remaining_text.dart';
import 'package:smart_warranty/features/warranty/presentation/status_badge.dart';
import 'package:smart_warranty/features/warranty/providers.dart';

Widget host(Widget child, {String locale = 'vi'}) => MaterialApp(
  locale: Locale(locale),
  theme: buildTheme(Brightness.light),
  localizationsDelegates: [
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

DateTime d(int y, int m, int day) => DateTime.utc(y, m, day);

String format(String locale, DateTime? end, DateTime today) {
  final info = warrantyInfoOf(end, today);
  return remainingText(
    lookupAppLocalizations(Locale(locale)),
    remainingTimeOf(info),
  );
}

void main() {
  group('remainingText', () {
    final today = d(2026, 6, 15);
    final cases = <String, (DateTime?, String, String)>{
      '>365': (d(2027, 8, 20), 'Còn 1 năm 2 tháng', '1 year 2 months left'),
      '2 years': (d(2028, 6, 15), 'Còn 2 năm', '2 years left'),
      '31-365': (d(2026, 11, 20), 'Còn 5 tháng', '5 months left'),
      '1 month': (d(2026, 7, 16), 'Còn 1 tháng', '1 month left'),
      '2-30': (d(2026, 6, 27), 'Còn 12 ngày', '12 days left'),
      '1': (d(2026, 6, 16), 'Còn 1 ngày', '1 day left'),
      '0': (
        d(2026, 6, 15),
        'Hôm nay là ngày cuối bảo hành',
        'Last day of warranty today',
      ),
      '-1': (d(2026, 6, 14), 'Hết hạn hôm qua', 'Expired yesterday'),
      '-2': (d(2026, 6, 13), 'Hết hạn 2 ngày trước', 'Expired 2 days ago'),
      '< -30': (
        d(2026, 3, 10),
        'Hết hạn 3 tháng trước',
        'Expired 3 months ago',
      ),
      'none': (
        null,
        'Chưa có thông tin bảo hành',
        'No warranty information yet',
      ),
    };
    cases.forEach((name, c) {
      test(name, () {
        expect(format('vi', c.$1, today), c.$2);
        expect(format('en', c.$1, today), c.$3);
      });
    });
  });

  group('StatusBadge', () {
    const expected = {
      WarrantyStatus.active: (AppIcons.shieldCheck, 'Còn bảo hành'),
      WarrantyStatus.expiringSoon: (AppIcons.clock, 'Sắp hết'),
      WarrantyStatus.expired: (AppIcons.shieldSlash, 'Đã hết'),
      WarrantyStatus.none: (AppIcons.question, 'Chưa có thông tin'),
    };
    expected.forEach((status, e) {
      testWidgets('$status shows icon and text', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(host(StatusBadge(status: status)));
        expect(find.text(e.$2), findsOneWidget);
        expect(
          find.byWidgetPredicate((w) => w is Icon && w.icon == e.$1),
          findsOneWidget,
        );
        expect(find.bySemanticsLabel(e.$2), findsOneWidget);
        handle.dispose();
      });
    });
  });

  group('StatusBadge variants', () {
    testWidgets('english labels', (tester) async {
      await tester.pumpWidget(
        host(
          const StatusBadge(status: WarrantyStatus.expiringSoon),
          locale: 'en',
        ),
      );
      expect(find.text('Expiring soon'), findsOneWidget);
    });

    testWidgets('text is at least 14 sp', (tester) async {
      await tester.pumpWidget(
        host(const StatusBadge(status: WarrantyStatus.active)),
      );
      final text = tester.widget<Text>(find.text('Còn bảo hành'));
      expect(text.style?.fontSize, greaterThanOrEqualTo(14));
    });

    testWidgets('dark theme uses dark tone', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          theme: buildTheme(Brightness.dark),
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: StatusBadge(status: WarrantyStatus.expired),
          ),
        ),
      );
      final box = tester.widget<DecoratedBox>(find.byType(DecoratedBox).last);
      expect(
        (box.decoration as BoxDecoration).color,
        StatusColors.dark.expired.bg,
      );
    });

    testWidgets('long label ellipsizes at large text scale', (tester) async {
      tester.view.physicalSize = const Size(200, 400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(3)),
          child: host(
            const SizedBox(
              width: 120,
              child: Align(
                alignment: Alignment.centerLeft,
                child: StatusBadge(status: WarrantyStatus.none),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('expiringSoonDaysProvider', () {
    int read(Map<String, String> settings) {
      final c = ProviderContainer(
        overrides: [initialSettingsProvider.overrideWithValue(settings)],
      );
      addTearDown(c.dispose);
      return c.read(expiringSoonDaysProvider);
    }

    test('defaults to 30', () => expect(read({}), 30));
    test(
      'negative falls back',
      () => expect(read({'expiring_soon_days': '-5'}), 30),
    );
    test('zero and huge values fall back', () {
      expect(read({'expiring_soon_days': '0'}), 30);
      expect(read({'expiring_soon_days': '366'}), 30);
      expect(read({'expiring_soon_days': '99999'}), 30);
    });
    test('the ends of the allowed range are accepted', () {
      expect(read({'expiring_soon_days': '1'}), 1);
      expect(read({'expiring_soon_days': '365'}), 365);
    });
    test('reads setting', () => expect(read({'expiring_soon_days': '14'}), 14));
    test(
      'invalid falls back',
      () => expect(read({'expiring_soon_days': 'x'}), 30),
    );
  });
}
