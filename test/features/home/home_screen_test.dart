import 'dart:async';

import 'package:finance_app/features/accounts/accounts.dart';
import 'package:finance_app/features/categories/categories.dart';
import 'package:finance_app/features/home/presentation/home_screen.dart'
    show HomeLayout;
import 'package:finance_app/features/settings/domain/app_settings.dart';
import 'package:finance_app/features/transactions/transactions.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/home_test_support.dart';

void main() {
  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  Future<void> pumpHome(
    WidgetTester tester,
    List<Override> overrides, {
    String locale = 'ru',
  }) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(buildHomeApp(overrides: overrides, locale: locale));
    await tester.pumpAndSettle();
  }

  testWidgets('Home показывает реальные счета и операции', (tester) async {
    final settings = FakeSettingsRepository();
    await pumpHome(
      tester,
      homeOverrides(
        settings: settings,
        balances: Stream.value([bankBalance]),
        transactions: Stream.value([cafeExpense]),
      ),
    );

    expect(find.text('Текущий баланс'), findsOneWidget);
    expect(find.text('Мои деньги'), findsOneWidget);
    expect(find.text('Доходы'), findsOneWidget);
    expect(find.text('Расходы'), findsOneWidget);
    expect(find.text('Активные счета'), findsOneWidget);
    expect(find.text('Операции'), findsOneWidget);
    expect(find.text('1 234,56 RUB'), findsOneWidget);
    expect(find.text('Кафе'), findsOneWidget);
    expect(find.text('Обед'), findsOneWidget);
    // Сумма операции и итог дня совпадают, поэтому виджетов два.
    expect(find.text('−150,00 RUB'), findsNWidgets(2));
    expect(find.text('Основной'), findsNothing);

    await tester.tap(find.text('Активные счета'));
    await tester.pumpAndSettle();

    expect(find.text('Основной'), findsOneWidget);
    expect(find.text('Банковский счет · RUB'), findsOneWidget);
    expect(find.text('1 234,56 RUB'), findsNWidgets(2));
  });

  testWidgets('Home показывает пустые состояния', (tester) async {
    final settings = FakeSettingsRepository();
    await pumpHome(
      tester,
      homeOverrides(
        settings: settings,
        balances: Stream.value(<AccountBalance>[]),
        transactions: Stream.value(<TransactionRecord>[]),
        categories: Stream.value(<Category>[]),
      ),
    );

    expect(find.text('Операций пока нет'), findsOneWidget);

    await tester.tap(find.text('Активные счета'));
    await tester.pumpAndSettle();

    expect(find.text('Счетов пока нет'), findsOneWidget);
  });

  testWidgets('Home показывает skeleton при загрузке', (tester) async {
    final balances = StreamController<List<AccountBalance>>();
    final transactions = StreamController<List<TransactionRecord>>();
    addTearDown(balances.close);
    addTearDown(transactions.close);

    final settings = FakeSettingsRepository(
      initial: const AppSettings(
        defaultCurrency: 'RUB',
        themeMode: ThemeModeSetting.light,
        locale: 'ru',
        activeSpaceId: 'space-1',
        accountsExpanded: true,
      ),
    );

    await pumpHome(
      tester,
      homeOverrides(
        settings: settings,
        balances: balances.stream,
        transactions: transactions.stream,
      ),
    );

    expect(find.byKey(const Key('home-your-money-skeleton')), findsOneWidget);
    expect(find.byKey(const Key('home-accounts-skeleton')), findsOneWidget);
    expect(find.byKey(const Key('home-transactions-skeleton')), findsOneWidget);
  });

  testWidgets('Home показывает inline-ошибки внутри секций', (tester) async {
    final settings = FakeSettingsRepository(
      initial: const AppSettings(
        defaultCurrency: 'RUB',
        themeMode: ThemeModeSetting.light,
        locale: 'ru',
        activeSpaceId: 'space-1',
        accountsExpanded: true,
      ),
    );

    await pumpHome(
      tester,
      homeOverrides(
        settings: settings,
        balances: Stream.error(StateError('balances failed')),
        transactions: Stream.error(StateError('transactions failed')),
        categories: Stream.value(<Category>[]),
      ),
    );

    expect(find.text('Не удалось рассчитать доходы и расходы'), findsOneWidget);
    expect(find.text('Не удалось загрузить счета'), findsOneWidget);
    expect(find.text('Не удалось загрузить операции'), findsOneWidget);
  });

  testWidgets('раскрытие Active Accounts сохраняется в настройках', (
    tester,
  ) async {
    final settings = FakeSettingsRepository();
    final overrides = homeOverrides(
      settings: settings,
      balances: Stream.value([bankBalance]),
      transactions: Stream.value([cafeExpense]),
    );

    await pumpHome(tester, overrides);
    expect(find.text('Основной'), findsNothing);

    await tester.tap(find.text('Активные счета'));
    await tester.pumpAndSettle();

    expect(find.text('Основной'), findsOneWidget);
    expect(settings.value.accountsExpanded, isTrue);
    expect(settings.saveCount, 1);

    await tester.pumpWidget(buildHomeApp(overrides: overrides));
    await tester.pumpAndSettle();

    expect(find.text('Основной'), findsOneWidget);
  });

  testWidgets('Home центрирует и ограничивает контент на широком экране', (
    tester,
  ) async {
    const size = Size(1024, 900);
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      buildHomeApp(
        overrides: homeOverrides(
          settings: FakeSettingsRepository(),
          balances: Stream.value([bankBalance]),
          transactions: Stream.value([cafeExpense]),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final content = find.byKey(const Key('home-content'));
    expect(content, findsOneWidget);
    final renderBox = tester.renderObject<RenderBox>(content);
    expect(renderBox.size.width, HomeLayout.maxContentWidth);
    expect(
      tester.getTopLeft(content).dx,
      closeTo((size.width - HomeLayout.maxContentWidth) / 2, 1),
    );
  });

  testWidgets('Home полностью локализуется на английский', (tester) async {
    final settings = FakeSettingsRepository(
      initial: const AppSettings(
        defaultCurrency: 'RUB',
        themeMode: ThemeModeSetting.light,
        locale: 'en',
        activeSpaceId: 'space-1',
      ),
    );
    await pumpHome(
      tester,
      homeOverrides(
        settings: settings,
        balances: Stream.value([bankBalance]),
        transactions: Stream.value([cafeExpense]),
      ),
      locale: 'en',
    );

    expect(find.text('Current Balance'), findsOneWidget);
    expect(find.text('Your Money'), findsOneWidget);
    expect(find.text('Income'), findsOneWidget);
    expect(find.text('Expenses'), findsOneWidget);
    expect(find.text('Active Accounts'), findsOneWidget);
    expect(find.text('Transactions'), findsOneWidget);
    expect(find.text('1,234.56 RUB'), findsOneWidget);
    expect(find.text('−150.00 RUB'), findsNWidgets(2));

    await tester.tap(find.text('Active Accounts'));
    await tester.pumpAndSettle();
    expect(find.text('Bank account · RUB'), findsOneWidget);
  });
}
