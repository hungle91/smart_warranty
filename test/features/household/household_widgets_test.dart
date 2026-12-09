import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/features/household/domain/member_repository.dart';
import 'package:smart_warranty/features/household/presentation/household_page.dart';
import 'package:smart_warranty/features/household/presentation/member_picker.dart';
import 'package:smart_warranty/features/household/providers.dart';
import 'package:smart_warranty/features/taxonomy/domain/classifier_choice.dart';

import '../../support/fakes.dart';

Widget host(Widget child, MemberRepository repo) => ProviderScope(
  overrides: [memberRepositoryProvider.overrideWithValue(repo)],
  child: MaterialApp(
    locale: const Locale('vi'),
    localizationsDelegates: [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  ),
);

void main() {
  testWidgets('the empty list explains itself and offers to add one', (
    tester,
  ) async {
    await tester.pumpWidget(host(const HouseholdPage(), FakeMemberRepo()));
    await tester.pumpAndSettle();
    expect(find.text('Thêm thành viên'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Thêm thành viên'));
    await tester.pumpAndSettle();
    expect(find.text('Lưu'), findsOneWidget);
    expect(find.byTooltip('Thành viên mới'), findsOneWidget);
  });

  testWidgets('add a member, then delete after the warning', (tester) async {
    final repo = FakeMemberRepo(affected: 3);
    await tester.pumpWidget(host(const HouseholdPage(), repo));
    await tester.pumpAndSettle();
    expect(find.text('Chỉ lưu trên máy này, chưa đồng bộ'), findsOneWidget);
    expect(find.text('Chưa có thành viên nào'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Mẹ');
    await tester.enterText(find.byType(TextField).last, 'Chủ nhà');
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    expect(find.text('Mẹ'), findsOneWidget);
    expect(find.text('Chủ nhà'), findsOneWidget);

    await tester.tap(find.byTooltip('Thao tác cho Mẹ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa'));
    await tester.pumpAndSettle();
    expect(find.text('3 đồ sẽ bỏ người phụ trách.'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Xóa'));
    await tester.pumpAndSettle();
    expect(find.text('Chưa có thành viên nào'), findsOneWidget);
  });

  testWidgets('the picker creates a member in place and picks it', (
    tester,
  ) async {
    ClassifierChoice? picked;
    await tester.pumpWidget(
      host(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => picked = await showMemberPicker(context),
            child: const Text('open'),
          ),
        ),
        FakeMemberRepo(),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+ Tạo mới'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Bố');
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    expect(picked, ClassifierChoice.only('m0'));
  });
}
