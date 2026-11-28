import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/di.dart';
import '../domain/budget.dart';

final currentMonthProvider = Provider<String>((ref) {
  final now = DateTime.now();
  return '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}';
});

final budgetsProvider = StreamProvider.family<List<Budget>, String>((
  ref,
  month,
) {
  final settings = ref.watch(settingsProvider).value;
  return ref
      .watch(budgetRepositoryProvider)
      .watchForMonth(settings?.activeSpaceId ?? '', month);
});

final budgetSummaryProvider = FutureProvider.family<BudgetSummary, String>((
  ref,
  id,
) async {
  final budgets = await ref.watch(budgetRepositoryProvider).getAll();
  final budget = budgets.firstWhere((item) => item.id == id);
  return ref.watch(budgetServiceProvider).summary(budget);
});
