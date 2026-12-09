import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/core/default_currency.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/items/domain/item.dart';
import 'package:smart_warranty/features/items/providers.dart';
import 'package:smart_warranty/features/support_directory/application/support_loader.dart';
import 'package:smart_warranty/features/support_directory/domain/support_directory.dart';
import 'package:smart_warranty/features/support_directory/presentation/support_page.dart';
import 'package:smart_warranty/features/support_directory/providers.dart';

final directory = parseSupportDirectory(
  utf8.encode(
    jsonEncode({
      'format': 1,
      'country': 'VN',
      'version': 1,
      'entries': [
        {
          'brand_key': 'lg',
          'support_url': 'https://www.lg.com/vn/support',
          'phone': ['1800 1503', '028 3925 3456'],
          'email': 'cs@lg.com',
          'verified_on': '2026-11-01',
        },
      ],
    }),
  ),
  country: 'VN',
)!;

void main() {
  setUpAll(() => initializeDateFormatting());

  final launched = <Uri>[];

  Future<void> pump(
    WidgetTester tester, {
    String? brand = 'LG',
    bool deleted = false,
    bool comfort = false,
    String device = 'vi_VN',
    Map<String, String> settings = const {},
    SupportLookup? lookup,
  }) async {
    launched.clear();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          watchedItemProvider.overrideWith(
            (ref, id) => Stream.value(
              deleted ? null : Item(id: 'i1', name: 'Tủ lạnh', brand: brand),
            ),
          ),
          initialSettingsProvider.overrideWithValue(settings),
          deviceLocaleProvider.overrideWithValue(device),
          supportLookupProvider.overrideWith(
            (ref, country) async =>
                lookup ?? SupportReady(directory, DateTime.utc(2026, 11, 20)),
          ),
          urlLauncherProvider.overrideWithValue((uri) async {
            launched.add(uri);
            return true;
          }),
        ],
        child: MaterialApp(
          locale: const Locale('vi'),
          theme: buildTheme(Brightness.light, comfort: comfort),
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SupportPage(itemId: 'i1'),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the matched brand and opens its actions', (tester) async {
    await pump(tester);
    expect(find.text('Xác minh ngày 01/11/2026'), findsOneWidget);
    expect(find.textContaining('cập nhật ngày 20/11/2026'), findsOneWidget);

    await tester.tap(find.text('Gọi 1800 1503'));
    await tester.tap(find.text('028 3925 3456'));
    await tester.tap(find.text('Trang web'));
    await tester.tap(find.text('Gửi email'));
    await tester.pump();
    expect(launched, [
      Uri.parse('tel:18001503'),
      Uri.parse('tel:02839253456'),
      Uri.parse('https://www.lg.com/vn/support'),
      Uri.parse('mailto:cs@lg.com'),
    ]);
  });

  testWidgets('a deleted item says so instead of loading forever', (
    tester,
  ) async {
    await pump(tester, deleted: true);
    expect(find.text('Không tìm thấy đồ.'), findsOneWidget);
    expect(find.text('Quay lại'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('an item without a brand says so', (tester) async {
    await pump(tester, brand: null);
    expect(find.text('Đồ này chưa có hãng.'), findsOneWidget);
    expect(find.text('Quay lại'), findsOneWidget);
  });

  testWidgets('the country label keeps 4 dp from the edge in Comfort View', (
    tester,
  ) async {
    await pump(tester, comfort: true);
    final label = tester.getRect(find.text('Quốc gia'));
    final width = tester.view.physicalSize.width / tester.view.devicePixelRatio;
    expect(width - label.right, greaterThanOrEqualTo(4));
  });

  testWidgets('says when the brand is not listed', (tester) async {
    await pump(tester, brand: 'Sony');
    expect(find.text('Chưa có thông tin hỗ trợ cho Sony.'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Chọn quốc gia'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Sửa hãng'), findsOneWidget);
  });

  testWidgets('shows the country being viewed, and Change opens the list', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Việt Nam · Đổi'), findsOneWidget);
    await tester.tap(find.text('Việt Nam · Đổi'));
    await tester.pumpAndSettle();
    expect(find.text('Tìm quốc gia'), findsOneWidget);
  });

  testWidgets('marks data that could not be refreshed', (tester) async {
    await pump(
      tester,
      lookup: SupportReady(
        directory,
        DateTime.utc(2026, 9, 1),
        refreshFailed: true,
      ),
    );
    expect(find.textContaining('Không tải được bản mới'), findsOneWidget);
  });

  testWidgets('offline without a cache offers a retry', (tester) async {
    await pump(tester, lookup: const SupportOffline());
    expect(find.text('Thử lại'), findsOneWidget);
  });

  testWidgets('a country without a file', (tester) async {
    await pump(tester, lookup: const SupportNotPublished());
    expect(
      find.text('Chưa có danh bạ hỗ trợ cho quốc gia này.'),
      findsOneWidget,
    );
  });

  testWidgets('a locale without a region asks for a country', (tester) async {
    await pump(tester, device: 'en');
    expect(find.text('Gọi 1800 1503'), findsNothing);
    await tester.tap(find.text('Chọn quốc gia'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'viet');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Việt Nam'));
    await tester.pumpAndSettle();
    expect(find.text('Gọi 1800 1503'), findsOneWidget);
  });

  testWidgets('any listed country is looked up, without an app update', (
    tester,
  ) async {
    final asked = <String>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          watchedItemProvider.overrideWith(
            (ref, id) => Stream.value(
              Item(id: 'i1', name: 'Kühlschrank', brand: 'Bosch'),
            ),
          ),
          initialSettingsProvider.overrideWithValue(const {}),
          deviceLocaleProvider.overrideWithValue('de_DE'),
          supportLookupProvider.overrideWith((ref, country) async {
            asked.add(country);
            return const SupportNotPublished();
          }),
        ],
        child: MaterialApp(
          locale: const Locale('vi'),
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SupportPage(itemId: 'i1'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(asked, ['DE']);
  });
}
