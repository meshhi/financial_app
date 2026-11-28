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

class AnalyticsService {
  const AnalyticsService(this._transactions, this._categories, this._converter);

  final TransactionRepository _transactions;
  final CategoryRepository _categories;
  final AmountConverter _converter;

  Future<List<CategoryTotal>> expenseByCategory({
    required String spaceId,
    required DateTime month,
    required String currencyCode,
  }) async {
    final from = DateTime.utc(month.year, month.month);
    final to = DateTime.utc(month.year, month.month + 1, 0, 23, 59, 59, 999);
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

    for (final transaction in transactions) {
      if (transaction.kind != TransactionKind.expense) {
        continue;
      }
      for (final posting in transaction.postings) {
        // Проводка уже выражена в валюте счета. Исторический курс операции
        // относится к исходной валюте и в отчете не используется: для приведения
        // к валюте отчета применяется справочный курс.
        final converted = await _converter.toCurrency(
          minor: posting.amountMinor,
          from: posting.currencyCode,
          to: currencyCode,
        );
        totals[transaction.categoryId] =
            (totals[transaction.categoryId] ?? BigInt.zero) + converted;
      }
    }

    return totals.entries
        .map(
          (entry) => CategoryTotal(
            entry.key,
            // Подпись для удаленной категории подставляется в UI по categoryId,
            // чтобы доменный сервис не зависел от локализации.
            labelById[entry.key] ?? '',
            entry.value,
            currencyCode,
          ),
        )
        .toList()
      ..sort((a, b) => b.amountMinor.compareTo(a.amountMinor));
  }
}
