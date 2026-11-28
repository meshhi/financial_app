import 'package:finance_app/features/budgets/domain/budget.dart';
import 'package:finance_app/features/budgets/domain/budget_progress.dart';
import 'package:flutter_test/flutter_test.dart';

BudgetSummary _summary(BigInt limit, BigInt spent) {
  final budget = Budget(
    id: 'budget-1',
    spaceId: 'space-1',
    periodMonth: '2026-11',
    amountMinor: limit,
    currencyCode: 'RUB',
    createdAt: DateTime.utc(2026, 11, 1),
    updatedAt: DateTime.utc(2026, 11, 1),
  );
  return BudgetSummary(budget, spent, limit - spent);
}

void main() {
  group('BudgetProgressX', () {
    test('до 80% статус нормальный', () {
      final summary = _summary(BigInt.from(10000), BigInt.from(7999));
      expect(summary.progressStatus, BudgetProgressStatus.normal);
      expect(summary.progressRatio, closeTo(0.7999, 0.00001));
    });

    test('ровно 80% — предупреждение', () {
      final summary = _summary(BigInt.from(10000), BigInt.from(8000));
      expect(summary.progressStatus, BudgetProgressStatus.nearLimit);
    });

    test('сто процентов и больше — превышение', () {
      expect(
        _summary(BigInt.from(10000), BigInt.from(10000)).progressStatus,
        BudgetProgressStatus.exceeded,
      );
      expect(
        _summary(BigInt.from(10000), BigInt.from(15000)).progressStatus,
        BudgetProgressStatus.exceeded,
      );
      expect(
        _summary(BigInt.from(10000), BigInt.from(15000)).progressRatio,
        1.0,
      );
    });

    test('нулевой лимит не делит на ноль', () {
      expect(
        _summary(BigInt.zero, BigInt.zero).progressStatus,
        BudgetProgressStatus.normal,
      );
      expect(_summary(BigInt.zero, BigInt.zero).progressRatio, 0.0);
      expect(
        _summary(BigInt.zero, BigInt.one).progressStatus,
        BudgetProgressStatus.exceeded,
      );
      expect(_summary(BigInt.zero, BigInt.one).progressRatio, 1.0);
    });
  });
}
