import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/theme/app_theme.dart';
import 'package:smart_warranty/app/theme/comfort.dart';
import 'package:smart_warranty/app/theme/phosphor_icons.dart';
import 'package:smart_warranty/core/utils/result.dart';
import 'package:smart_warranty/core/widgets/app_icon_button.dart';
import 'package:smart_warranty/features/taxonomy/domain/classifier.dart';
import 'package:smart_warranty/features/taxonomy/domain/classifier_choice.dart';
import 'package:smart_warranty/features/taxonomy/domain/classifier_repository.dart';
import 'package:smart_warranty/features/taxonomy/presentation/classifier_dialogs.dart';
import 'package:smart_warranty/features/taxonomy/presentation/classifier_picker.dart';
import 'package:smart_warranty/features/taxonomy/presentation/classifier_management_page.dart';
import 'package:smart_warranty/features/taxonomy/providers.dart';

import '../../support/fakes.dart';

Widget host(
  Widget child, {
  String locale = 'vi',
  List<Override> overrides = const [],
  ThemeData? theme,
}) => ProviderScope(
  overrides: overrides,
  child: MaterialApp(
    theme: theme,
    locale: Locale(locale),
    localizationsDelegates: [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  ),
);

class _FailingRepo extends FakeClassifierRepo {
  _FailingRepo()
    : super(const [
        Classifier(
          id: 'c1',
          name: 'Đồ cổ',
          iconKey: 'package',
          isSystem: false,
          isHidden: false,
          sortOrder: 0,
        ),
      ]);

  @override
  Future<Result<void>> delete(String id) async =>
      const Err(UnknownFailure('db'));

  @override
  Future<Result<void>> setHidden(String id, {required bool hidden}) async =>
      const Err(UnknownFailure('db'));
}

void main() {
  for (final comfort in [false, true]) {
    testWidgets('the FAB never covers the last row menu (comfort: $comfort)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      if (comfort) {
        tester.platformDispatcher.textScaleFactorTestValue = comfortTextFactor;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      }
      final repo = _FakeRepo([
        for (var i = 0; i < 12; i++)
          Classifier(
            id: 'c$i',
            name: 'Mục $i',
            iconKey: 'package',
            isSystem: false,
            isHidden: false,
            sortOrder: i,
          ),
        const Classifier(
          id: 'new-id',
          name: 'Vừa tạo',
          iconKey: 'package',
          isSystem: false,
          isHidden: false,
          sortOrder: 99,
        ),
      ]);
      await tester.pumpWidget(
        host(
          const ClassifierManagementPage(),
          theme: buildTheme(Brightness.light, comfort: comfort),
          overrides: [
            classifierRepositoryProvider.overrideWith((ref, kind) => repo),
          ],
        ),
      );
      await tester.pumpAndSettle();

      final menu = find.descendant(
        of: find.widgetWithText(ListTile, 'Vừa tạo'),
        matching: find.byIcon(AppIcons.dotsThreeVertical),
      );
      final list = find.byType(ListView).first;
      await tester.scrollUntilVisible(
        menu,
        200,
        scrollable: find.descendant(
          of: list,
          matching: find.byType(Scrollable),
        ),
      );
      await tester.drag(list, const Offset(0, -2000));
      await tester.pumpAndSettle();

      final fab = tester.getRect(find.byType(FloatingActionButton).first);
      final button = tester.getRect(
        find.ancestor(
          of: menu,
          matching: find.byWidgetPredicate((w) => w is AppMenuButton),
        ),
      );
      expect(button.overlaps(fab), isFalse);
      expect(menu.hitTestable(), findsOneWidget);
      await tester.tap(menu);
      await tester.pumpAndSettle();
      expect(find.text('Đổi tên'), findsOneWidget);
    });
  }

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

  for (final action in ['Ẩn', 'Xóa']) {
    testWidgets('a failed "$action" is reported', (tester) async {
      await tester.pumpWidget(
        host(
          const ClassifierManagementPage(),
          overrides: [
            classifierRepositoryProvider.overrideWith(
              (ref, kind) => _FailingRepo(),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(AppIcons.dotsThreeVertical));
      await tester.pumpAndSettle();
      await tester.tap(find.text(action));
      await tester.pumpAndSettle();
      if (action == 'Xóa') {
        await tester.tap(find.widgetWithText(FilledButton, 'Xóa'));
        await tester.pumpAndSettle();
      }
      expect(find.byType(SnackBar), findsOneWidget);
    });
  }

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

  testWidgets('each row menu is labelled with its item name', (tester) async {
    final handle = tester.ensureSemantics();
    final repo = _FakeRepo(const [
      Classifier(
        id: 'c1',
        name: 'Đồ cổ',
        iconKey: 'package',
        isSystem: false,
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
    expect(
      tester.getSemantics(find.byIcon(AppIcons.dotsThreeVertical)).tooltip,
      'Thao tác cho Đồ cổ',
    );
    handle.dispose();
  });

  testWidgets('tapping a row renames it; the FAB says what it creates', (
    tester,
  ) async {
    final repo = _FakeRepo(const [
      Classifier(
        id: 'c1',
        name: 'Đồ cổ',
        iconKey: 'package',
        isSystem: false,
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
    expect(find.byTooltip('Danh mục mới'), findsOneWidget);
    await tester.tap(find.text('Đồ cổ'));
    await tester.pumpAndSettle();
    expect(find.byType(ClassifierNameDialog), findsOneWidget);
    expect(find.byIcon(AppIcons.dotsThreeVertical), findsOneWidget);
  });

  testWidgets('the delete button uses the error color pair', (tester) async {
    final theme = buildTheme(Brightness.light);
    await tester.pumpWidget(
      host(const DeleteClassifierDialog(name: 'X', count: 0), theme: theme),
    );
    final material = tester.widget<Material>(
      find.descendant(
        of: find.byType(FilledButton),
        matching: find.byType(Material),
      ),
    );
    expect(material.color, theme.colorScheme.error);
    expect(material.textStyle!.color, theme.colorScheme.onError);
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
  group('picker sheet', () {
    final repo = _FakeRepo(const [
      Classifier(
        id: 'sys_cat_television',
        name: null,
        iconKey: 'television',
        isSystem: true,
        isHidden: false,
        sortOrder: 0,
      ),
      Classifier(
        id: 'c1',
        name: 'Đồ cổ',
        iconKey: 'package',
        isSystem: false,
        isHidden: false,
        sortOrder: 10,
      ),
    ]);

    Future<ClassifierChoice? Function()> open(
      WidgetTester tester, {
      ClassifierChoice selected = ClassifierChoice.unassigned,
    }) async {
      tester.view.physicalSize = const Size(800, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      ClassifierChoice? result;
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async => result = await showClassifierPicker(
                  context,
                  kind: ClassifierKind.category,
                  selected: selected,
                ),
                child: const Text('open'),
              ),
            ),
          ),
          overrides: [
            classifierRepositoryProvider.overrideWith((ref, kind) => repo),
          ],
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      return () => result;
    }

    testWidgets('lists items, uncategorized and create-new; search filters', (
      tester,
    ) async {
      await open(tester);
      expect(find.text('Chưa phân loại'), findsOneWidget);
      expect(find.text('Tivi'), findsOneWidget);
      expect(find.text('Đồ cổ'), findsOneWidget);
      expect(find.text('+ Tạo mới'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'cổ');
      await tester.pumpAndSettle();
      expect(find.text('Tivi'), findsNothing);
      expect(find.text('Đồ cổ'), findsOneWidget);
      expect(find.text('Chưa phân loại'), findsNothing);

      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('Không có kết quả'), findsOneWidget);
    });

    testWidgets('the current pick is marked by a check and in semantics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await open(tester, selected: ClassifierChoice.only('c1'));
      expect(find.text('Danh mục'), findsOneWidget);
      final picked = find.ancestor(
        of: find.text('Đồ cổ'),
        matching: find.byType(ListTile),
      );
      expect(
        find.descendant(of: picked, matching: find.byIcon(AppIcons.check)),
        findsOneWidget,
      );
      expect(find.byIcon(AppIcons.check), findsOneWidget);
      expect(
        tester.getSemantics(picked),
        matchesSemantics(
          label: 'Đồ cổ',
          isSelected: true,
          hasSelectedState: true,
          isButton: true,
          isEnabled: true,
          hasEnabledState: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('selecting an item returns its id', (tester) async {
      final result = await open(tester);
      await tester.tap(find.text('Đồ cổ'));
      await tester.pumpAndSettle();
      expect(result()?.id, 'c1');
    });

    testWidgets('uncategorized returns a pick with null id', (tester) async {
      final result = await open(tester);
      await tester.tap(find.text('Chưa phân loại'));
      await tester.pumpAndSettle();
      expect(result(), isNotNull);
      expect(result()!.id, isNull);
    });

    testWidgets('create-new creates and returns the new id', (tester) async {
      final result = await open(tester);
      await tester.tap(find.text('+ Tạo mới'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        ),
        'Mới',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Lưu'));
      await tester.pumpAndSettle();
      expect(result()?.id, 'new-id');
    });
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
  Future<Result<Classifier>> create(String name) async => Ok(
    Classifier(
      id: 'new-id',
      name: name,
      iconKey: 'package',
      isSystem: false,
      isHidden: false,
      sortOrder: 99,
    ),
  );

  @override
  Future<Result<void>> rename(String id, String name) =>
      throw UnimplementedError();

  @override
  Future<Result<void>> setHidden(String id, {required bool hidden}) =>
      throw UnimplementedError();
}
