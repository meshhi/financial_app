import 'package:finance_app/app/di.dart';
import 'package:finance_app/features/analytics/application/report_providers.dart';
import 'package:finance_app/features/analytics/domain/analytics_service.dart';
import 'package:finance_app/features/analytics/presentation/analytics_screen.dart';
import 'package:finance_app/features/currencies/currencies.dart';
import 'package:finance_app/features/home/home.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/home_test_support.dart';

HomeMoneySummary _summary() {
  return HomeMoneySummary(
    currencyCode: 'RUB',
    decimalDigits: 2,
    totalBalanceMinor: BigInt.from(123456),
    incomeMinor: BigInt.from(100000),
    expenseMinor: BigInt.from(15000),
  );
}

List<Override> _overrides({
  required HomeMoneySummary summary,
  ExpenseBreakdown? breakdown,
  Object? breakdownError,
}) {
  return [
    settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
    clockProvider.overrideWithValue(() => fixedNow),
    currenciesProvider.overrideWith((ref) => Stream.value([rub])),
    homeSummaryProvider.overrideWith((ref) => Future.value(summary)),
    reportExpensesProvider.overrideWith(
      (ref) => breakdownError != null
          ? Future.error(breakdownError)
          : Future.value(
              breakdown ??
                  const ExpenseBreakdown(categories: [], unconvertedCount: 0),
            ),
    ),
    reportDynamicsProvider.overrideWith((ref) => Future.value(const [])),
  ];
}

Future<void> _pumpReport(
  WidgetTester tester, {
  required List<Override> overrides,
}) async {
  await tester.binding.setSurfaceSize(const Size(390, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    buildScreenApp(child: const AnalyticsScreen(), overrides: overrides),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  testWidgets('Report показывает сводку, категории и предупреждение о курсе', (
    tester,
  ) async {
    await _pumpReport(
      tester,
      overrides: _overrides(
        summary: _summary(),
        breakdown: ExpenseBreakdown(
          categories: [
            CategoryTotal('category-1', 'Кафе', BigInt.from(15000), 'RUB'),
          ],
          unconvertedCount: 1,
        ),
      ),
    );

    expect(find.text('Отчет'), findsWidgets);
    expect(find.text('Сводка за период'), findsOneWidget);
    expect(find.text('Расходы по категориям'), findsOneWidget);
    expect(find.text('Кафе'), findsOneWidget);
    expect(find.text('150,00 RUB'), findsWidgets);
    expect(find.text('Без курса: 1 запись'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is AppBar && widget.leading == null,
      ),
      findsOneWidget,
    );
  });

  testWidgets('Report показывает пустое состояние', (tester) async {
    await _pumpReport(
      tester,
      overrides: _overrides(
        summary: _summary(),
        breakdown: const ExpenseBreakdown(categories: [], unconvertedCount: 0),
      ),
    );

    expect(find.text('Нет расходов за выбранный период'), findsOneWidget);
    expect(find.text('Без курса: 1 запись'), findsNothing);
  });

  testWidgets('Report показывает inline-ошибку расходов', (tester) async {
    await _pumpReport(
      tester,
      overrides: _overrides(
        summary: _summary(),
        breakdownError: StateError('failed'),
      ),
    );

    expect(
      find.text('Не удалось загрузить расходы по категориям'),
      findsWidgets,
    );
  });
}
