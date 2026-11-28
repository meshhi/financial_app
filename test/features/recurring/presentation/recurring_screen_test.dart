import 'package:finance_app/app/di.dart';
import 'package:finance_app/design_system/design_system.dart';
import 'package:finance_app/features/accounts/accounts.dart';
import 'package:finance_app/features/currencies/currencies.dart';
import 'package:finance_app/features/recurring/presentation/recurring_screen.dart';
import 'package:finance_app/features/settings/domain/app_settings.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/fake_repositories.dart';
import '../../../support/fake_services.dart';
import '../../../support/home_test_support.dart';
import '../../../support/screen_test_support.dart';

List<Override> _overrides({
  String? activeSpaceId = 'space-1',
  FakeRecurringRepository? repository,
  FakeRecurringService? service,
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
    clockProvider.overrideWithValue(() => fixedNow),
    currenciesProvider.overrideWith((ref) => Stream.value([rub])),
    accountBalancesProvider.overrideWith(
      (ref) => Stream.value([
        AccountBalance(bankAccount, bankAccount.initialBalanceMinor),
      ]),
    ),
    recurringRepositoryProvider.overrideWithValue(
      repository ?? FakeRecurringRepository(const []),
    ),
    if (service != null) recurringServiceProvider.overrideWithValue(service),
  ];
}

Future<void> _pumpScreen(
  WidgetTester tester, {
  required List<Override> overrides,
}) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    buildRoutedScreenApp(child: const RecurringScreen(), overrides: overrides),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('ошибка materializeDue показывается в SnackBar', (tester) async {
    final service = FakeRecurringService(error: Exception('boom'));
    await _pumpScreen(
      tester,
      overrides: [
        ..._overrides(),
        recurringServiceProvider.overrideWithValue(service),
      ],
    );

    await tester.tap(find.byIcon(Icons.sync_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Ошибка: Exception: boom'), findsOneWidget);
    expect(service.callCount, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('создание правила без активного пространства показывает ошибку', (
    tester,
  ) async {
    final repository = FakeRecurringRepository(const []);
    await _pumpScreen(
      tester,
      overrides: _overrides(
        activeSpaceId: null,
        repository: repository,
        service: FakeRecurringService(),
      ),
    );

    await tester.tap(find.byType(FloatingAddButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '100');
    await tester.tap(find.byType(AppPrimaryButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Финансовое пространство не создано'), findsOneWidget);
    expect(repository.saved, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('отрицательная сумма правила не сохраняется', (tester) async {
    final repository = FakeRecurringRepository(const []);
    await _pumpScreen(
      tester,
      overrides: _overrides(
        repository: repository,
        service: FakeRecurringService(),
      ),
    );

    await tester.tap(find.byType(FloatingAddButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '-1');
    await tester.tap(find.byType(AppPrimaryButton));
    await tester.pumpAndSettle();

    expect(find.text('Сумма должна быть больше нуля'), findsOneWidget);
    expect(repository.saved, isEmpty);
    expect(tester.takeException(), isNull);
  });
}
