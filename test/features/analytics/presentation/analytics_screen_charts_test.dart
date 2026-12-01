import 'package:finance_app/app/di.dart';
import 'package:finance_app/features/analytics/application/report_providers.dart';
import 'package:finance_app/features/analytics/domain/analytics_service.dart';
import 'package:finance_app/features/analytics/domain/daily_flow_breakdown.dart';
import 'package:finance_app/features/analytics/presentation/analytics_screen.dart';
import 'package:finance_app/features/currencies/currencies.dart';
import 'package:finance_app/features/home/home.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/home_test_support.dart';

HomeMoneySummary _summary() => HomeMoneySummary(
  currencyCode: 'RUB',
  decimalDigits: 2,
  totalBalanceMinor: BigInt.from(123456),
  incomeMinor: BigInt.from(100000),
  expenseMinor: BigInt.from(15000),
);

List<Override> _overrides({
  ExpenseBreakdown? breakdown,
  Object? breakdownError,
  List<DailyFlowBreakdown>? dynamics,
  Object? dynamicsError,
}) {
  return [
    settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
    clockProvider.overrideWithValue(() => fixedNow),
    currenciesProvider.overrideWith((ref) => Stream.value([rub])),
    homeSummaryProvider.overrideWith((ref) => Future.value(_summary())),
    reportExpensesProvider.overrideWith(
      (ref) => breakdownError != null
          ? Future.error(breakdownError)
          : Future.value(
              breakdown ??
                  const ExpenseBreakdown(categories: [], unconvertedCount: 0),
            ),
    ),
    reportDynamicsProvider.overrideWith(
      (ref) => dynamicsError != null
          ? Future.error(dynamicsError)
          : Future.value(dynamics ?? const <DailyFlowBreakdown>[]),
    ),
  ];
}

Future<void> _pump(WidgetTester tester, List<Override> overrides) async {
  await tester.binding.setSurfaceSize(const Size(390, 1600));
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

  testWidgets('Dynamics: empty state', (tester) async {
    await _pump(tester, _overrides(dynamics: const []));
    expect(find.text('Нет данных для графика'), findsWidgets);
  });

  testWidgets('Dynamics: error state with retry', (tester) async {
    await _pump(tester, _overrides(dynamicsError: StateError('failed')));
    expect(find.text('Не удалось построить динамику'), findsWidgets);
  });

  testWidgets('Dynamics: data state renders chart', (tester) async {
    final data = [
      DailyFlowBreakdown(
        date: DateTime(2026, 11, 10),
        incomeMinor: BigInt.from(100000),
        expenseMinor: BigInt.from(20000),
        netMinor: BigInt.from(80000),
        currencyCode: 'RUB',
      ),
      DailyFlowBreakdown(
        date: DateTime(2026, 11, 11),
        incomeMinor: BigInt.from(50000),
        expenseMinor: BigInt.from(10000),
        netMinor: BigInt.from(40000),
        currencyCode: 'RUB',
      ),
      DailyFlowBreakdown(
        date: DateTime(2026, 11, 12),
        incomeMinor: BigInt.from(0),
        expenseMinor: BigInt.from(5000),
        netMinor: BigInt.from(-5000),
        currencyCode: 'RUB',
      ),
    ];
    await _pump(tester, _overrides(dynamics: data));
    expect(find.text('Динамика'), findsOneWidget);
  });

  testWidgets('Donut: empty state', (tester) async {
    await _pump(
      tester,
      _overrides(
        breakdown: const ExpenseBreakdown(categories: [], unconvertedCount: 0),
      ),
    );
    expect(find.text('Нет данных для графика'), findsWidgets);
  });

  testWidgets('Donut: error state', (tester) async {
    await _pump(tester, _overrides(breakdownError: StateError('failed')));
    expect(
      find.text('Не удалось загрузить расходы по категориям'),
      findsWidgets,
    );
  });

  testWidgets('Chart type switcher present', (tester) async {
    await _pump(tester, _overrides(dynamics: const []));
    expect(find.text('линейный'), findsOneWidget);
    expect(find.text('площадной'), findsOneWidget);
    expect(find.text('столбчатый'), findsOneWidget);
  });
}
