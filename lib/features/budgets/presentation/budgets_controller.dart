import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/di.dart';
import '../../../core/domain/finance_failure.dart';
import '../../../app/locale/locale_provider.dart';
import '../../categories/categories.dart';
import '../../home/home.dart';
import '../application/plan_summary_service.dart';
import '../domain/budget.dart';

/// Месяц Plan совпадает с периодом Home/Report и не хранится между запусками.
final currentMonthProvider = Provider<String>((ref) {
  final period = ref.watch(homePeriodProvider);
  final now = ref.watch(clockProvider)();
  final start = period.range(now).start;
  return '${start.year.toString().padLeft(4, '0')}-${start.month.toString().padLeft(2, '0')}';
});

final budgetsProvider = StreamProvider.family<List<Budget>, String>((
  ref,
  month,
) async* {
  final settings = await ref.watch(settingsProvider.future);
  final spaceId = settings.activeSpaceId;
  if (spaceId == null || spaceId.isEmpty) {
    throw const FinancialSpaceMissingFailure();
  }
  yield* ref.watch(budgetRepositoryProvider).watchForMonth(spaceId, month);
});

final budgetSummaryProvider = FutureProvider.family<BudgetSummary, String>((
  ref,
  id,
) async {
  final budgets = await ref.watch(budgetRepositoryProvider).getAll();
  final budget = budgets.where((item) => item.id == id).firstOrNull;
  if (budget == null) throw const NotFoundFailure('Бюджет не найден');
  return ref.watch(budgetServiceProvider).summary(budget);
});

/// Данные Plan: бюджеты месяца со статусами и сводка в валюте отчета.
final planDataProvider = FutureProvider<PlanData>((ref) async {
  final month = ref.watch(currentMonthProvider);
  final budgets = await ref.watch(budgetsProvider(month).future);
  final settings = await ref.watch(settingsProvider.future);
  final categories = await ref.watch(categoriesProvider.future);
  final l10n = await ref.watch(appLocalizationsProvider.future);

  return ref
      .watch(planSummaryServiceProvider)
      .build(
        budgets: budgets,
        categories: categories,
        currencyCode: settings.defaultCurrency,
        allCategoriesLabel: l10n.planAllCategories,
      );
});
