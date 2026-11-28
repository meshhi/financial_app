import 'package:finance_app/app/di.dart';
import 'package:finance_app/design_system/design_system.dart';
import 'package:finance_app/features/categories/categories.dart';
import 'package:finance_app/features/categories/presentation/categories_screen.dart';
import 'package:finance_app/features/settings/domain/app_settings.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/fake_repositories.dart';
import '../../../support/home_test_support.dart';
import '../../../support/screen_test_support.dart';

List<Override> _overrides({
  required FakeCategoryRepository repository,
  String? activeSpaceId,
}) {
  return [
    settingsRepositoryProvider.overrideWithValue(
      FakeSettingsRepository(
        initial: AppSettings(
          defaultCurrency: 'RUB',
          themeMode: ThemeModeSetting.light,
          locale: 'ru',
          activeSpaceId: activeSpaceId,
        ),
      ),
    ),
    categoriesProvider.overrideWith((ref) => Stream.value(const [])),
    categoryRepositoryProvider.overrideWithValue(repository),
  ];
}

Future<void> _pumpCategories(
  WidgetTester tester, {
  required List<Override> overrides,
}) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    buildRoutedScreenApp(
      child: const CategoriesScreen(),
      overrides: overrides,
      locale: 'ru',
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _saveCategory(WidgetTester tester, String name) async {
  await tester.tap(find.bySemanticsLabel('Добавить операцию'));
  await tester.pumpAndSettle();

  expect(find.text('Новая категория'), findsOneWidget);

  await tester.enterText(find.byType(TextField).first, name);
  await tester.tap(find.byType(AppPrimaryButton));
  await tester.pumpAndSettle();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('пустое имя категории показывает ошибку', (tester) async {
    final repository = FakeCategoryRepository(const []);
    await _pumpCategories(
      tester,
      overrides: _overrides(repository: repository),
    );

    await _saveCategory(tester, '');

    expect(find.text('Введите название категории'), findsOneWidget);
    expect(repository.saved, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'сохранение категории без финансового пространства показывает ошибку',
    (tester) async {
      final repository = FakeCategoryRepository(const []);
      await _pumpCategories(
        tester,
        overrides: _overrides(repository: repository),
      );

      await _saveCategory(tester, 'Кафе');

      expect(find.text('Финансовое пространство не создано'), findsOneWidget);
      expect(repository.saved, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('ошибка сохранения категории показывается без краша', (
    tester,
  ) async {
    final repository = FakeCategoryRepository(
      const [],
      upsertError: Exception('db error'),
    );
    await _pumpCategories(
      tester,
      overrides: _overrides(repository: repository, activeSpaceId: 'space-1'),
    );

    await _saveCategory(tester, 'Кафе');

    expect(find.text('Ошибка: Exception: db error'), findsOneWidget);
    expect(repository.saved, isEmpty);
    expect(tester.takeException(), isNull);
  });
}
