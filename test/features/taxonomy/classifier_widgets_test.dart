import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/phosphor_icons.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/features/taxonomy/domain/classifier.dart';
import 'package:smart_warranty/features/taxonomy/domain/classifier_repository.dart';
import 'package:smart_warranty/features/taxonomy/presentation/classifier_dialogs.dart';
import 'package:smart_warranty/features/taxonomy/presentation/classifier_management_page.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';

Widget host(
  Widget child, {
  String locale = 'vi',
  List<Override> overrides = const [],
}) => ProviderScope(
  overrides: overrides,
  child: MaterialApp(
    locale: Locale(locale),
    localizationsDelegates: [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  ),
);

void main() {
  group('DeleteClassifierDialog', () {
    testWidgets('shows the number of affected items (vi)', (tester) async {
      await tester.pumpWidget(
        host(const DeleteClassifierDialog(name: 'Đồ cổ', count: 3)),
      );
      expect(find.text('Xóa "Đồ cổ"?'), findsOneWidget);
      expect(find.text('3 đồ sẽ chuyển về Chưa phân loại.'), findsOneWidget);
    });

    testWidgets('shows the number of affected items (en)', (tester) async {
      await tester.pumpWidget(
        host(
          const DeleteClassifierDialog(name: 'Antiques', count: 1),
          locale: 'en',
        ),
      );
      expect(find.text('1 item will move to Uncategorized.'), findsOneWidget);
    });

    testWidgets('zero items reads as unaffected', (tester) async {
      await tester.pumpWidget(
        host(const DeleteClassifierDialog(name: 'X', count: 0)),
      );
      expect(find.text('Không có đồ nào bị ảnh hưởng.'), findsOneWidget);
    });
  });

  testWidgets('management page: delete confirm shows affected item count', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = _FakeRepo([
      const Classifier(
        id: 'sys_cat_television',
        name: null,
        iconKey: 'television',
        isSystem: true,
        isHidden: false,
        sortOrder: 0,
      ),
      const Classifier(
        id: 'c1',
        name: 'Đồ cổ',
        iconKey: 'package',
        isSystem: false,
        isHidden: false,
        sortOrder: 10,
      ),
    ], affected: 3);

    await tester.pumpWidget(
      host(
        const ClassifierManagementPage(),
        overrides: [
          classifierRepositoryProvider.overrideWith((ref, kind) => repo),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tivi'), findsOneWidget);
    final row = find.widgetWithText(ListTile, 'Đồ cổ');
    await tester.tap(
      find.descendant(
        of: row,
        matching: find.byIcon(AppIcons.dotsThreeVertical),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa'));
    await tester.pumpAndSettle();

    expect(find.text('Xóa "Đồ cổ"?'), findsOneWidget);
    expect(find.text('3 đồ sẽ chuyển về Chưa phân loại.'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Xóa'));
    await tester.pumpAndSettle();
    expect(repo.deleted, ['c1']);
  });

  testWidgets('system items have no delete action', (tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = _FakeRepo(const [
      Classifier(
        id: 'sys_cat_television',
        name: null,
        iconKey: 'television',
        isSystem: true,
        isHidden: false,
        sortOrder: 0,
      ),
    ]);
    await tester.pumpWidget(
      host(
        const ClassifierManagementPage(),
        overrides: [
          classifierRepositoryProvider.overrideWith((ref, kind) => repo),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(AppIcons.dotsThreeVertical));
    await tester.pumpAndSettle();
    expect(find.text('Đổi tên'), findsOneWidget);
    expect(find.text('Xóa'), findsNothing);
  });
}

class _FakeRepo implements ClassifierRepository {
  _FakeRepo(this.items, {this.affected = 0});

  final List<Classifier> items;
  final int affected;
  final deleted = <String>[];

  @override
  Stream<List<Classifier>> watchAll({bool includeHidden = false}) =>
      Stream.value(items);

  @override
  Future<List<Classifier>> list({bool includeHidden = false}) async => items;

  @override
  Future<int> countItems(String id) async => affected;

  @override
  Future<Result<void>> delete(String id) async {
    deleted.add(id);
    return const Ok(null);
  }

  @override
  Future<Result<Classifier>> get(String id) => throw UnimplementedError();

  @override
  Future<Result<Classifier>> create(String name) => throw UnimplementedError();

  @override
  Future<Result<void>> rename(String id, String name) =>
      throw UnimplementedError();

  @override
  Future<Result<void>> setHidden(String id, {required bool hidden}) =>
      throw UnimplementedError();
}
