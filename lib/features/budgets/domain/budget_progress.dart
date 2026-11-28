import 'budget.dart';

/// Статус бюджета относительно лимита.
enum BudgetProgressStatus { normal, nearLimit, exceeded }

extension BudgetProgressX on BudgetSummary {
  /// Доля использованного лимита в диапазоне 0..1.
  double get progressRatio {
    final limit = budget.amountMinor;
    if (limit <= BigInt.zero) {
      return spentMinor > BigInt.zero ? 1.0 : 0.0;
    }
    final ratio = spentMinor.toDouble() / limit.toDouble();
    return ratio.isNegative ? 0.0 : ratio.clamp(0.0, 1.0);
  }

  /// 80% — предупреждение, 100% и выше — превышение.
  BudgetProgressStatus get progressStatus {
    final limit = budget.amountMinor;
    if (limit <= BigInt.zero) {
      return spentMinor > BigInt.zero
          ? BudgetProgressStatus.exceeded
          : BudgetProgressStatus.normal;
    }
    if (spentMinor >= limit) return BudgetProgressStatus.exceeded;
    if (spentMinor * BigInt.from(5) >= limit * BigInt.from(4)) {
      return BudgetProgressStatus.nearLimit;
    }
    return BudgetProgressStatus.normal;
  }
}
