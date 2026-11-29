import 'package:finance_app/app/di.dart';
import 'package:finance_app/features/budgets/application/plan_summary_service.dart';
import 'package:finance_app/features/categories/categories.dart';
import 'package:finance_app/features/currencies/currencies.dart';
import 'package:finance_app/features/budgets/domain/budget.dart';
import 'package:finance_app/features/budgets/presentation/budgets_controller.dart';
import 'package:finance_app/features/budgets/presentation/budgets_screen.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/fake_repositories.dart';
import '../../../support/home_test_support.dart';

Budget _budget() {
  return Budget(
    id: 'budget-1',
    spaceId: 'space-1',
    categoryId: 'category-1',
    periodMonth: '2026-11',
    amountMinor: BigInt.from(10000),
    currencyCode: 'RUB',
    createdAt: DateTime.utc(2026, 11, 1),
    updatedAt: DateTime.utc(2026, 11, 1),
  );
}

PlanData _plan() {
  final budget = _budget();
  return PlanData(
    entries: [
      PlanBudgetEntry(
        summary: BudgetSummary(budget, BigInt.from(8000), BigInt.from(2000)),
        categoryName: 'Кафе',
        hasConversionGap: false,
      ),
    ],
    totals: PlanTotals(
      currencyCode: 'RUB',
      decimalDigits: 2,
      limitMinor: BigInt.from(10000),
      spentMinor: BigInt.from(8000),
      remainingMinor: BigInt.from(2000),
      unconvertedCount: 0,
    ),
  );
}

List<Override> _overrides({
  required List<Budget> budgets,
  PlanData? plan,
  Object? planError,
}) {
  return [
    settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
    clockProvider.overrideWithValue(() => fixedNow),
    currenciesProvider.overrideWith((ref) => Stream.value([rub])),
    categoriesProvider.overrideWith((ref) => Stream.value([cafeCategory])),
    budgetRepositoryProvider.overrideWithValue(FakeBudgetRepository(budgets)),
    planDataProvider.overrideWith(
      (ref) => planError != null
          ? Future.error(planError)
          : Future.value(plan ?? _plan()),
    ),
  ];
}

Future<void> _pumpPlan(
  WidgetTester tester, {
  required List<Override> overrides,
}) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    buildScreenApp(child: const BudgetsScreen(), overrides: overrides),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  testWidgets('Plan показывает сводку, категорию и статус 80%', (tester) async {
    await _pumpPlan(tester, overrides: _overrides(budgets: [_budget()]));

    expect(find.text('План'), findsWidgets);
    expect(find.text('Сводка бюджета'), findsOneWidget);
    expect(find.text('Лимит'), findsOneWidget);
    expect(find.text('Потрачено'), findsOneWidget);
    expect(find.text('Остаток'), findsOneWidget);
    expect(find.text('Кафе'), findsOneWidget);
    expect(find.text('Почти исчерпан'), findsOneWidget);
    expect(find.text('100,00 RUB'), findsWidgets);
    expect(find.text('80,00 RUB'), findsWidgets);
    expect(find.text('20,00 RUB'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is AppBar && widget.leading == null,
      ),
      findsOneWidget,
    );
  });

  testWidgets('Plan показывает пустое состояние', (tester) async {
    await _pumpPlan(tester, overrides: _overrides(budgets: const []));

    expect(find.text('Бюджетов за выбранный период нет'), findsOneWidget);
    expect(find.text('Кафе'), findsNothing);
  });

  testWidgets('Plan показывает inline-ошибку сводки', (tester) async {
    await _pumpPlan(
      tester,
      overrides: _overrides(
        budgets: [_budget()],
        planError: StateError('failed'),
      ),
    );

    // Ошибка сводки показывается и в блоке сводки, и в списке бюджетов.
    expect(find.text('Не удалось рассчитать сводку бюджета'), findsNWidgets(2));
  });
}
