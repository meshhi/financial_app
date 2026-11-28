import 'package:finance_app/core/domain/recurring.dart';
import 'package:finance_app/core/domain/transaction_kind.dart';
import 'package:finance_app/core/services/id_generator.dart';
import 'package:finance_app/core/services/ledger.dart';
import 'package:finance_app/features/recurring/domain/recurring_rule.dart';
import 'package:finance_app/features/recurring/domain/recurring_service.dart';
import 'package:finance_app/features/transactions/domain/transaction_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_repositories.dart';

DateTime get _now => DateTime.utc(2026, 11, 28, 12);

RecurringService _service([List<RecurringRule> rules = const []]) {
  return RecurringService(
    rules: FakeRecurringRepository(rules),
    transactions: FakeTransactionRepository(const []),
    transactionService: TransactionService(
      accounts: FakeAccountRepository(const []),
      transactions: FakeTransactionRepository(const []),
      ids: const IdGenerator(),
      clock: () => _now,
      ledger: const Ledger(),
    ),
    clock: () => _now,
  );
}

void main() {
  test('без счетов и правил материализация возвращает ноль', () async {
    await expectLater(_service().materializeDue(), completion(0));
  });

  test('просроченное правило без счетов не роняет материализацию', () async {
    final rule = RecurringRule(
      id: 'rule-1',
      spaceId: 'space-1',
      kind: TransactionKind.expense,
      targetAccountId: 'missing-account',
      amountMinor: BigInt.from(1000),
      currencyCode: 'RUB',
      targetCurrencyCode: 'RUB',
      intervalCount: 1,
      intervalUnit: RecurringIntervalUnit.month,
      nextRunAt: DateTime.utc(2026, 11, 27),
      createdAt: _now,
      updatedAt: _now,
    );

    await expectLater(_service([rule]).materializeDue(), completion(0));
  });
}
