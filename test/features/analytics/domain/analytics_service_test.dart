import 'package:finance_app/core/domain/exchange_rate.dart';
import 'package:finance_app/core/domain/posting.dart';
import 'package:finance_app/core/domain/posting_effect.dart';
import 'package:finance_app/core/domain/transaction_kind.dart';
import 'package:finance_app/features/analytics/domain/analytics_service.dart';
import 'package:finance_app/features/currencies/domain/amount_converter.dart';
import 'package:finance_app/features/transactions/transactions.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_repositories.dart';
import '../../../support/home_test_support.dart';

final _from = DateTime.utc(2026, 11, 1);
final _to = DateTime.utc(2026, 11, 30, 23, 59, 59);

TransactionRecord _record({
  required String id,
  required TransactionKind kind,
  required String currencyCode,
  required BigInt amountMinor,
  String? categoryId,
  BigInt? rateValue,
}) {
  return TransactionRecord(
    id: id,
    spaceId: 'space-1',
    kind: kind,
    categoryId: categoryId,
    occurredAt: DateTime.utc(2026, 11, 15),
    rateValue: rateValue,
    createdAt: DateTime.utc(2026, 11, 15),
    updatedAt: DateTime.utc(2026, 11, 15),
    postings: [
      Posting(
        id: '$id-posting',
        transactionId: id,
        accountId: 'account-1',
        amountMinor: amountMinor,
        effect: PostingEffect.decrease,
        currencyCode: currencyCode,
      ),
    ],
  );
}

void main() {
  test(
    'расходы по категориям исключают доходы и считают суммы в валюте отчета',
    () async {
      final breakdown =
          await AnalyticsService(
            FakeTransactionRepository([
              _record(
                id: 'expense-rub',
                kind: TransactionKind.expense,
                currencyCode: 'RUB',
                amountMinor: BigInt.from(15000),
                categoryId: 'category-1',
              ),
              _record(
                id: 'income-rub',
                kind: TransactionKind.income,
                currencyCode: 'RUB',
                amountMinor: BigInt.from(500000),
                categoryId: 'category-1',
              ),
            ]),
            FakeCategoryRepository(const []),
            AmountConverter(FakeCurrencyRepository(currencies: const [rub])),
          ).expenseByCategory(
            spaceId: 'space-1',
            from: _from,
            to: _to,
            currencyCode: 'RUB',
          );

      expect(breakdown.unconvertedCount, 0);
      expect(breakdown.categories, hasLength(1));
      expect(breakdown.categories.single.amountMinor, BigInt.from(15000));
      expect(breakdown.categories.single.currencyCode, 'RUB');
    },
  );

  test(
    'операция без справочного курса попадает в счётчик, а не подменяется',
    () async {
      final breakdown =
          await AnalyticsService(
            FakeTransactionRepository([
              _record(
                id: 'expense-rub',
                kind: TransactionKind.expense,
                currencyCode: 'RUB',
                amountMinor: BigInt.from(15000),
                categoryId: 'category-1',
              ),
              _record(
                id: 'expense-usd',
                kind: TransactionKind.expense,
                currencyCode: 'USD',
                amountMinor: BigInt.from(100),
                categoryId: 'category-1',
                rateValue: BigInt.from(200),
              ),
            ]),
            FakeCategoryRepository(const []),
            AmountConverter(FakeCurrencyRepository(currencies: const [rub])),
          ).expenseByCategory(
            spaceId: 'space-1',
            from: _from,
            to: _to,
            currencyCode: 'RUB',
          );

      expect(breakdown.unconvertedCount, 1);
      expect(breakdown.categories, hasLength(1));
      expect(breakdown.categories.single.amountMinor, BigInt.from(15000));
    },
  );

  test('справочный курс приводится к валюте отчета', () async {
    final breakdown =
        await AnalyticsService(
          FakeTransactionRepository([
            _record(
              id: 'expense-usd',
              kind: TransactionKind.expense,
              currencyCode: 'USD',
              amountMinor: BigInt.from(100),
              categoryId: 'category-1',
            ),
          ]),
          FakeCategoryRepository(const []),
          AmountConverter(
            FakeCurrencyRepository(
              currencies: const [rub],
              rates: {
                'USD>RUB': ExactRate(
                  fromCode: 'USD',
                  toCode: 'RUB',
                  value: BigInt.from(100),
                  scale: 0,
                ),
              },
            ),
          ),
        ).expenseByCategory(
          spaceId: 'space-1',
          from: _from,
          to: _to,
          currencyCode: 'RUB',
        );

    expect(breakdown.unconvertedCount, 0);
    expect(breakdown.categories.single.amountMinor, BigInt.from(10000));
  });
}
