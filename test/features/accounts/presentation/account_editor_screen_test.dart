import 'package:finance_app/app/di.dart';
import 'package:finance_app/design_system/design_system.dart';
import 'package:finance_app/features/accounts/presentation/account_editor_screen.dart';
import 'package:finance_app/features/currencies/currencies.dart';
import 'package:finance_app/features/settings/domain/app_settings.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/fake_repositories.dart';
import '../../../support/home_test_support.dart';
import '../../../support/screen_test_support.dart';

List<Override> _overrides({
  required FakeAccountRepository repository,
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
    currenciesProvider.overrideWith((ref) => Stream.value([rub])),
    accountRepositoryProvider.overrideWithValue(repository),
  ];
}

Future<void> _pumpEditor(
  WidgetTester tester, {
  required List<Override> overrides,
}) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    buildRoutedScreenApp(
      child: const AccountEditorScreen(accountId: null),
      overrides: overrides,
      initialLocation: '/accounts/new',
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _saveAccount(WidgetTester tester, String name) async {
  await tester.enterText(find.byType(TextField).first, name);
  await tester.tap(find.byType(AppPrimaryButton));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('сохранение без финансового пространства показывает ошибку', (
    tester,
  ) async {
    final repository = FakeAccountRepository(const []);
    await _pumpEditor(tester, overrides: _overrides(repository: repository));

    await _saveAccount(tester, 'Новый счет');

    expect(find.text('Финансовое пространство не создано'), findsOneWidget);
    expect(repository.saved, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ошибка сохранения счета показывается без краша', (tester) async {
    final repository = FakeAccountRepository(
      const [],
      upsertError: Exception('db error'),
    );
    await _pumpEditor(
      tester,
      overrides: _overrides(repository: repository, activeSpaceId: 'space-1'),
    );

    await _saveAccount(tester, 'Новый счет');

    expect(find.text('Ошибка: Exception: db error'), findsOneWidget);
    expect(repository.saved, isEmpty);
    expect(find.text('accounts'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'новый счет сохраняется с активным пространством и открывает список',
    (tester) async {
      final repository = FakeAccountRepository(const []);
      await _pumpEditor(
        tester,
        overrides: _overrides(repository: repository, activeSpaceId: 'space-1'),
      );

      await _saveAccount(tester, 'Новый счет');
      await tester.pumpAndSettle();

      expect(repository.saved, hasLength(1));
      expect(repository.saved.single.spaceId, 'space-1');
      expect(repository.saved.single.name, 'Новый счет');
      expect(find.text('accounts'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
