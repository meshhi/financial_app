import '../../../core/domain/finance_failure.dart';
import '../../../core/domain/transaction_kind.dart';
import '../../currencies/domain/amount_converter.dart';
import '../../transactions/domain/transaction_repository.dart';
import 'budget.dart';

class BudgetService {
  const BudgetService(this._transactions, this._converter);

  final TransactionRepository _transactions;
  final AmountConverter _converter;

  Future<BudgetSummary> summary(Budget budget) async {
    const invalidPeriod = ValidationFailure('Некорректный период бюджета');
    final parsed = budget.periodMonth.split('-');
    if (parsed.length != 2) throw invalidPeriod;
    final year = int.tryParse(parsed[0]);
    final month = int.tryParse(parsed[1]);
    if (year == null || month == null || month < 1 || month > 12) {
      throw invalidPeriod;
    }
    final from = DateTime.utc(year, month);
    final to = DateTime.utc(year, month + 1, 0, 23, 59, 59, 999);
    final transactions = await _transactions.findBetween(
      from,
      to,
      spaceId: budget.spaceId,
      categoryId: budget.categoryId,
    );

    var spent = BigInt.zero;
    for (final transaction in transactions) {
      if (transaction.kind != TransactionKind.expense) {
        continue;
      }
      for (final posting in transaction.postings) {
        if (posting.currencyCode == budget.currencyCode) {
          spent += posting.amountMinor;
          continue;
        }
        spent += await _converter.toCurrency(
          minor: posting.amountMinor,
          from: posting.currencyCode,
          to: budget.currencyCode,
        );
      }
    }
    return BudgetSummary(budget, spent, budget.amountMinor - spent);
  }
}
