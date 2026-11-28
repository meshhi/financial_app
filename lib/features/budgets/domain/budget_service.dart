import '../../../core/domain/transaction_kind.dart';
import '../../currencies/domain/amount_converter.dart';
import '../../transactions/domain/transaction_repository.dart';
import 'budget.dart';

class BudgetService {
  const BudgetService(this._transactions, this._converter);

  final TransactionRepository _transactions;
  final AmountConverter _converter;

  Future<BudgetSummary> summary(Budget budget) async {
    final parsed = budget.periodMonth.split('-');
    final year = int.parse(parsed[0]);
    final month = int.parse(parsed[1]);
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
