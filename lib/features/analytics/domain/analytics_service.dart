import '../../../core/domain/finance_failure.dart';
import 'daily_flow_breakdown.dart';
import '../../../core/domain/transaction_kind.dart';
import '../../categories/domain/category_repository.dart';
import '../../currencies/domain/amount_converter.dart';
import '../../transactions/domain/transaction_repository.dart';

class CategoryTotal {
  final String? categoryId;
  final String label;
  final BigInt amountMinor;
  final String currencyCode;

  const CategoryTotal(
    this.categoryId,
    this.label,
    this.amountMinor,
    this.currencyCode,
  );
}

/// Расходы по категориям за период с учётом операций без курса.
class ExpenseBreakdown {
  const ExpenseBreakdown({
    required this.categories,
    required this.unconvertedCount,
  });

  final List<CategoryTotal> categories;
  final int unconvertedCount;
}

class AnalyticsService {
  const AnalyticsService(this._transactions, this._categories, this._converter);

  final TransactionRepository _transactions;
  final CategoryRepository _categories;
  final AmountConverter _converter;

  Future<ExpenseBreakdown> expenseByCategory({
    required String spaceId,
    required DateTime from,
    required DateTime to,
    required String currencyCode,
  }) async {
    final transactions = await _transactions.findBetween(
      from,
      to,
      spaceId: spaceId,
    );
    final categories = await _categories.getAll();
    final labelById = {
      for (final category in categories) category.id: category.name,
    };
    final totals = <String?, BigInt>{};
    var unconvertedCount = 0;

    for (final transaction in transactions) {
      if (transaction.kind != TransactionKind.expense) {
        continue;
      }
      for (final posting in transaction.postings) {
        // Исторический курс операции относится к исходной валюте и в отчете
        // не используется: для приведения к валюте отчета применяется
        // справочный курс. Операции без курса не подменяются, а учитываются
        // отдельным счётчиком.
        final BigInt converted;
        try {
          converted = await _converter.toCurrency(
            minor: posting.amountMinor,
            from: posting.currencyCode,
            to: currencyCode,
          );
        } on FinanceFailure {
          unconvertedCount++;
          continue;
        }
        totals[transaction.categoryId] =
            (totals[transaction.categoryId] ?? BigInt.zero) + converted;
      }
    }

    final items =
        totals.entries
            .map(
              (entry) => CategoryTotal(
                entry.key,
                // Подпись для удаленной категории подставляется в UI по
                // categoryId, чтобы доменный сервис не зависел от
                // локализации.
                labelById[entry.key] ?? '',
                entry.value,
                currencyCode,
              ),
            )
            .toList()
          ..sort((a, b) => b.amountMinor.compareTo(a.amountMinor));

    return ExpenseBreakdown(
      categories: items,
      unconvertedCount: unconvertedCount,
    );
  }

  Future<List<DailyFlowBreakdown>> dailyFlow({
    required String spaceId,
    required DateTime from,
    required DateTime to,
    required String currencyCode,
    DateTime? now,
  }) async {
    final transactions = await _transactions.findBetween(
      from,
      to,
      spaceId: spaceId,
    );

    final relevant = transactions
        .where(
          (transaction) =>
              transaction.kind == TransactionKind.income ||
              transaction.kind == TransactionKind.expense,
        )
        .toList();

    if (relevant.isEmpty) {
      return const <DailyFlowBreakdown>[];
    }

    final today = (now ?? DateTime.now());
    final todayDate = DateTime(today.year, today.month, today.day);

    // Разрешённые дни: от начала периода до конца, но не позже сегодня.
    final allowedDays = <DateTime>[];
    var cursor = DateTime(from.year, from.month, from.day);
    final toDate = DateTime(to.year, to.month, to.day);
    while (!cursor.isAfter(toDate)) {
      if (!cursor.isAfter(todayDate)) {
        allowedDays.add(cursor);
      }
      cursor = cursor.add(const Duration(days: 1));
    }

    final incomeByDay = <DateTime, BigInt>{};
    final expenseByDay = <DateTime, BigInt>{};
    for (final day in allowedDays) {
      incomeByDay[day] = BigInt.zero;
      expenseByDay[day] = BigInt.zero;
    }

    for (final transaction in relevant) {
      final day = DateTime(
        transaction.occurredAt.year,
        transaction.occurredAt.month,
        transaction.occurredAt.day,
      );
      if (!incomeByDay.containsKey(day)) {
        continue;
      }
      for (final posting in transaction.postings) {
        final BigInt converted;
        try {
          converted = await _converter.toCurrency(
            minor: posting.amountMinor,
            from: posting.currencyCode,
            to: currencyCode,
          );
        } on FinanceFailure {
          // Операция без курса не подменяется нулём: исключается из серий.
          continue;
        }
        if (transaction.kind == TransactionKind.income) {
          incomeByDay[day] = incomeByDay[day]! + converted;
        } else {
          expenseByDay[day] = expenseByDay[day]! + converted;
        }
      }
    }

    return allowedDays
        .map(
          (day) => DailyFlowBreakdown(
            date: day,
            incomeMinor: incomeByDay[day]!,
            expenseMinor: expenseByDay[day]!,
            netMinor: incomeByDay[day]! - expenseByDay[day]!,
            currencyCode: currencyCode,
          ),
        )
        .toList();
  }
}
