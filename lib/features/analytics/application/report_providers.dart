import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/di.dart';
import '../../../core/domain/finance_failure.dart';
import '../../home/home.dart';
import '../domain/analytics_service.dart';

/// Расходы по категориям за период, выбранный на Home.
final reportExpensesProvider = FutureProvider<ExpenseBreakdown>((ref) async {
  final settings = await ref.watch(settingsProvider.future);
  final spaceId = settings.activeSpaceId;
  if (spaceId == null || spaceId.isEmpty) {
    throw const FinancialSpaceMissingFailure();
  }
  final period = ref.watch(homePeriodProvider);
  final now = ref.watch(clockProvider)();
  final range = period.range(now);

  return ref
      .watch(analyticsServiceProvider)
      .expenseByCategory(
        spaceId: spaceId,
        from: range.start,
        to: range.end,
        currencyCode: settings.defaultCurrency,
      );
});
