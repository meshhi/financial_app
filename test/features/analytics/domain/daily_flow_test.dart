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
final _now = DateTime.utc(2026, 11, 30, 12);

TransactionRecord _record({
  required String id,
  required TransactionKind kind,
  required String currencyCode,
  required BigInt amountMinor,
  required DateTime occurredAt,
}) {
  return TransactionRecord(
    id: id,
    spaceId: 'space-1',
    kind: kind,
    occurredAt: occurredAt,
    createdAt: occurredAt,
    updatedAt: occurredAt,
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
  test('агрегирует доходы и расходы по дням и исключает переводы', () async {
    final service = AnalyticsService(
      FakeTransactionRepository([
        _record(
          id: 'income-1',
          kind: TransactionKind.income,
          currencyCode: 'RUB',
          amountMinor: BigInt.from(100000),
          occurredAt: DateTime.utc(2026, 11, 10, 9),
        ),
        _record(
          id: 'expense-1',
          kind: TransactionKind.expense,
          currencyCode: 'RUB',
          amountMinor: BigInt.from(20000),
          occurredAt: DateTime.utc(2026, 11, 10, 12),
        ),
        _record(
          id: 'expense-2',
          kind: TransactionKind.expense,
          currencyCode: 'RUB',
          amountMinor: BigInt.from(30000),
          occurredAt: DateTime.utc(2026, 11, 11, 12),
        ),
        _record(
          id: 'transfer-1',
          kind: TransactionKind.transfer,
          currencyCode: 'RUB',
          amountMinor: BigInt.from(50000),
          occurredAt: DateTime.utc(2026, 11, 12, 12),
        ),
      ]),
      FakeCategoryRepository(const []),
      AmountConverter(FakeCurrencyRepository(currencies: const [rub])),
    );

    final result = await service.dailyFlow(
      spaceId: 'space-1',
      from: _from,
      to: _to,
      currencyCode: 'RUB',
      now: _now,
    );

    expect(result, hasLength(30));
    final day10 = result.firstWhere((item) => item.date.day == 10);
    expect(day10.incomeMinor, BigInt.from(100000));
    expect(day10.expenseMinor, BigInt.from(20000));
    expect(day10.netMinor, BigInt.from(80000));
    final day11 = result.firstWhere((item) => item.date.day == 11);
    expect(day11.incomeMinor, BigInt.zero);
    expect(day11.expenseMinor, BigInt.from(30000));
    expect(day11.netMinor, BigInt.from(-30000));
    final day12 = result.firstWhere((item) => item.date.day == 12);
    expect(day12.incomeMinor, BigInt.zero);
    expect(day12.expenseMinor, BigInt.zero);
  });

  test('приводит мультивалютные суммы по справочному курсу', () async {
    final service = AnalyticsService(
      FakeTransactionRepository([
        _record(
          id: 'expense-usd',
          kind: TransactionKind.expense,
          currencyCode: 'USD',
          amountMinor: BigInt.from(100),
          occurredAt: DateTime.utc(2026, 11, 15, 12),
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
    );

    final result = await service.dailyFlow(
      spaceId: 'space-1',
      from: _from,
      to: _to,
      currencyCode: 'RUB',
      now: _now,
    );

    final day15 = result.firstWhere((item) => item.date.day == 15);
    expect(day15.expenseMinor, BigInt.from(10000));
    expect(day15.currencyCode, 'RUB');
  });

  test('операция без курса исключается, а не подменяется нулём', () async {
    final service = AnalyticsService(
      FakeTransactionRepository([
        _record(
          id: 'expense-rub',
          kind: TransactionKind.expense,
          currencyCode: 'RUB',
          amountMinor: BigInt.from(15000),
          occurredAt: DateTime.utc(2026, 11, 15, 12),
        ),
        _record(
          id: 'expense-usd',
          kind: TransactionKind.expense,
          currencyCode: 'USD',
          amountMinor: BigInt.from(100),
          occurredAt: DateTime.utc(2026, 11, 15, 12),
        ),
      ]),
      FakeCategoryRepository(const []),
      AmountConverter(FakeCurrencyRepository(currencies: const [rub])),
    );

    final result = await service.dailyFlow(
      spaceId: 'space-1',
      from: _from,
      to: _to,
      currencyCode: 'RUB',
      now: _now,
    );

    final day15 = result.firstWhere((item) => item.date.day == 15);
    expect(day15.expenseMinor, BigInt.from(15000));
  });

  test('будущие дни не включаются', () async {
    final service = AnalyticsService(
      FakeTransactionRepository([
        _record(
          id: 'expense-1',
          kind: TransactionKind.expense,
          currencyCode: 'RUB',
          amountMinor: BigInt.from(1000),
          occurredAt: DateTime.utc(2026, 11, 10, 12),
        ),
      ]),
      FakeCategoryRepository(const []),
      AmountConverter(FakeCurrencyRepository(currencies: const [rub])),
    );

    final result = await service.dailyFlow(
      spaceId: 'space-1',
      from: _from,
      to: _to,
      currencyCode: 'RUB',
      now: DateTime.utc(2026, 11, 15, 12),
    );

    expect(result, hasLength(15));
    expect(result.last.date.day, 15);
  });

  test('без операций возвращает пустой список', () async {
    final service = AnalyticsService(
      FakeTransactionRepository(const []),
      FakeCategoryRepository(const []),
      AmountConverter(FakeCurrencyRepository(currencies: const [rub])),
    );

    final result = await service.dailyFlow(
      spaceId: 'space-1',
      from: _from,
      to: _to,
      currencyCode: 'RUB',
      now: _now,
    );

    expect(result, isEmpty);
  });
}
