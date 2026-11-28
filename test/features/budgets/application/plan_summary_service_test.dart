import 'package:finance_app/core/domain/exchange_rate.dart';
import 'package:finance_app/core/domain/posting.dart';
import 'package:finance_app/core/domain/posting_effect.dart';
import 'package:finance_app/core/domain/transaction_kind.dart';
import 'package:finance_app/features/budgets/application/plan_summary_service.dart';
import 'package:finance_app/features/budgets/domain/budget.dart';
import 'package:finance_app/features/budgets/domain/budget_progress.dart';
import 'package:finance_app/features/budgets/domain/budget_service.dart';
import 'package:finance_app/features/categories/categories.dart';
import 'package:finance_app/features/currencies/currencies.dart';
import 'package:finance_app/features/currencies/domain/amount_converter.dart';
import 'package:finance_app/features/transactions/transactions.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_repositories.dart';
import '../../../support/home_test_support.dart';

const usd = Currency(
  code: 'USD',
  name: 'Доллар США',
  symbol: '\$',
  decimalDigits: 2,
);

final usdToRub = ExactRate(
  fromCode: 'USD',
  toCode: 'RUB',
  value: BigInt.from(100),
  scale: 0,
);

Budget _budget({String? categoryId, String code = 'RUB', int limit = 10000}) {
  return Budget(
    id: 'budget-1',
    spaceId: 'space-1',
    categoryId: categoryId,
    periodMonth: '2026-11',
    amountMinor: BigInt.from(limit),
    currencyCode: code,
    createdAt: DateTime.utc(2026, 11, 1),
    updatedAt: DateTime.utc(2026, 11, 1),
  );
}

TransactionRecord _expense(String id, String code, int minor) {
  return TransactionRecord(
    id: id,
    spaceId: 'space-1',
    kind: TransactionKind.expense,
    categoryId: 'category-1',
    occurredAt: DateTime.utc(2026, 11, 15),
    createdAt: DateTime.utc(2026, 11, 15),
    updatedAt: DateTime.utc(2026, 11, 15),
    postings: [
      Posting(
        id: '$id-posting',
        transactionId: id,
        accountId: 'account-1',
        amountMinor: BigInt.from(minor),
        effect: PostingEffect.decrease,
        currencyCode: code,
      ),
    ],
  );
}

PlanSummaryService _service({
  required List<TransactionRecord> records,
  required FakeCurrencyRepository currencies,
}) {
  final converter = AmountConverter(currencies);
  return PlanSummaryService(
    BudgetService(FakeTransactionRepository(records), converter),
    converter,
    currencies,
  );
}

void main() {
  test('список бюджетов получает имя категории и статус 80%', () async {
    final data =
        await _service(
          records: [_expense('expense-1', 'RUB', 8000)],
          currencies: FakeCurrencyRepository(currencies: const [rub]),
        ).build(
          budgets: [_budget(categoryId: 'category-1')],
          categories: [
            Category(
              id: 'category-1',
              spaceId: 'space-1',
              name: 'Кафе',
              kind: TransactionKind.expense,
              createdAt: DateTime.utc(2026, 1, 1),
              updatedAt: DateTime.utc(2026, 1, 1),
            ),
          ],
          currencyCode: 'RUB',
          allCategoriesLabel: 'Все категории',
        );

    expect(data.entries, hasLength(1));
    expect(data.entries.single.categoryName, 'Кафе');
    expect(data.entries.single.status, BudgetProgressStatus.nearLimit);
    expect(data.entries.single.hasConversionGap, isFalse);
    expect(data.totals.limitMinor, BigInt.from(10000));
    expect(data.totals.spentMinor, BigInt.from(8000));
    expect(data.totals.remainingMinor, BigInt.from(2000));
    expect(data.totals.status, BudgetProgressStatus.nearLimit);
    expect(data.totals.unconvertedCount, 0);
  });

  test(
    'лимит и расходы приводятся к валюте отчета по справочному курсу',
    () async {
      final data =
          await _service(
            records: [_expense('expense-1', 'USD', 50)],
            currencies: FakeCurrencyRepository(
              currencies: const [rub, usd],
              rates: {'USD>RUB': usdToRub},
            ),
          ).build(
            budgets: [_budget(categoryId: null, code: 'USD', limit: 100)],
            categories: const [],
            currencyCode: 'RUB',
            allCategoriesLabel: 'Все категории',
          );

      expect(data.entries.single.categoryName, 'Все категории');
      expect(data.totals.currencyCode, 'RUB');
      expect(data.totals.decimalDigits, 2);
      expect(data.totals.limitMinor, BigInt.from(10000));
      expect(data.totals.spentMinor, BigInt.from(5000));
      expect(data.totals.unconvertedCount, 0);
    },
  );

  test(
    'без курса бюджет не участвует в суммах и помечается предупреждением',
    () async {
      final data =
          await _service(
            records: [_expense('expense-1', 'USD', 50)],
            currencies: FakeCurrencyRepository(currencies: const [rub, usd]),
          ).build(
            budgets: [
              _budget(categoryId: 'category-1', code: 'USD', limit: 100),
            ],
            categories: const [],
            currencyCode: 'RUB',
            allCategoriesLabel: 'Все категории',
          );

      expect(data.entries, hasLength(1));
      expect(data.entries.single.summary, isNotNull);
      expect(data.entries.single.hasConversionGap, isTrue);
      expect(data.totals.limitMinor, BigInt.zero);
      expect(data.totals.spentMinor, BigInt.zero);
      expect(data.totals.unconvertedCount, 1);
    },
  );
}
