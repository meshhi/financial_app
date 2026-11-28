import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/di.dart';
import '../../../core/domain/finance_failure.dart';
import '../../categories/domain/category.dart';
import '../../currencies/domain/amount_converter.dart';
import '../../currencies/domain/currency_repository.dart';
import '../domain/budget.dart';
import '../domain/budget_progress.dart';
import '../domain/budget_service.dart';

/// Бюджет со статусом и суммами в валюте бюджета.
class PlanBudgetEntry {
  const PlanBudgetEntry({
    required this.summary,
    required this.categoryName,
    required this.hasConversionGap,
  });

  final BudgetSummary? summary;
  final String categoryName;
  final bool hasConversionGap;

  BudgetProgressStatus get status =>
      summary?.progressStatus ?? BudgetProgressStatus.normal;
  double get progress => summary?.progressRatio ?? 0.0;
}

/// Сводка Plan в валюте отчета.
class PlanTotals {
  const PlanTotals({
    required this.currencyCode,
    required this.decimalDigits,
    required this.limitMinor,
    required this.spentMinor,
    required this.remainingMinor,
    required this.unconvertedCount,
  });

  final String currencyCode;
  final int decimalDigits;
  final BigInt limitMinor;
  final BigInt spentMinor;
  final BigInt remainingMinor;
  final int unconvertedCount;

  double get progress {
    if (limitMinor <= BigInt.zero) {
      return spentMinor > BigInt.zero ? 1.0 : 0.0;
    }
    final ratio = spentMinor.toDouble() / limitMinor.toDouble();
    return ratio.isNegative ? 0.0 : ratio.clamp(0.0, 1.0);
  }

  BudgetProgressStatus get status {
    if (limitMinor <= BigInt.zero) {
      return spentMinor > BigInt.zero
          ? BudgetProgressStatus.exceeded
          : BudgetProgressStatus.normal;
    }
    if (spentMinor >= limitMinor) return BudgetProgressStatus.exceeded;
    if (spentMinor * BigInt.from(5) >= limitMinor * BigInt.from(4)) {
      return BudgetProgressStatus.nearLimit;
    }
    return BudgetProgressStatus.normal;
  }
}

class PlanData {
  const PlanData({required this.entries, required this.totals});

  final List<PlanBudgetEntry> entries;
  final PlanTotals totals;
}

/// Готовит сводку бюджета, не смешивая конвертацию с UI.
class PlanSummaryService {
  const PlanSummaryService(
    this._budgetService,
    this._converter,
    this._currencies,
  );

  final BudgetService _budgetService;
  final AmountConverter _converter;
  final CurrencyRepository _currencies;

  Future<PlanData> build({
    required List<Budget> budgets,
    required List<Category> categories,
    required String currencyCode,
    required String allCategoriesLabel,
  }) async {
    final names = {
      for (final category in categories) category.id: category.name,
    };
    final digits = await _digits(currencyCode);
    var limit = BigInt.zero;
    var spent = BigInt.zero;
    var unconverted = 0;
    final entries = <PlanBudgetEntry>[];

    for (final budget in budgets) {
      BudgetSummary? summary;
      var hasGap = false;
      try {
        summary = await _budgetService.summary(budget);
      } on FinanceFailure {
        hasGap = true;
      }

      BigInt? convertedLimit;
      BigInt? convertedSpent;
      if (summary != null) {
        convertedLimit = await _convertOrNull(
          budget.amountMinor,
          budget.currencyCode,
          currencyCode,
        );
        convertedSpent = await _convertOrNull(
          summary.spentMinor,
          budget.currencyCode,
          currencyCode,
        );
        hasGap = hasGap || convertedLimit == null || convertedSpent == null;
        if (convertedLimit != null) limit += convertedLimit;
        if (convertedSpent != null) spent += convertedSpent;
      }
      if (hasGap) unconverted++;

      entries.add(
        PlanBudgetEntry(
          summary: summary,
          categoryName: budget.categoryId == null
              ? allCategoriesLabel
              : names[budget.categoryId] ?? allCategoriesLabel,
          hasConversionGap: hasGap,
        ),
      );
    }

    return PlanData(
      entries: entries,
      totals: PlanTotals(
        currencyCode: currencyCode,
        decimalDigits: digits,
        limitMinor: limit,
        spentMinor: spent,
        remainingMinor: limit - spent,
        unconvertedCount: unconverted,
      ),
    );
  }

  Future<BigInt?> _convertOrNull(BigInt minor, String from, String to) async {
    try {
      return await _converter.toCurrency(minor: minor, from: from, to: to);
    } on FinanceFailure {
      return null;
    }
  }

  Future<int> _digits(String code) async {
    final currencies = await _currencies.getAll();
    for (final currency in currencies) {
      if (currency.code == code) return currency.decimalDigits;
    }
    return 2;
  }
}

final planSummaryServiceProvider = Provider<PlanSummaryService>((ref) {
  return PlanSummaryService(
    ref.watch(budgetServiceProvider),
    ref.watch(amountConverterProvider),
    ref.watch(currencyRepositoryProvider),
  );
});
