import 'package:finance_app/core/domain/finance_failure.dart';
import 'package:finance_app/features/budgets/domain/budget.dart';
import 'package:finance_app/features/budgets/domain/budget_service.dart';
import 'package:finance_app/features/currencies/domain/amount_converter.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_repositories.dart';
import '../../../support/home_test_support.dart';

void main() {
  test('некорректный период бюджета приводит к ValidationFailure', () async {
    final budget = Budget(
      id: 'budget-1',
      spaceId: 'space-1',
      periodMonth: 'broken',
      amountMinor: BigInt.from(10000),
      currencyCode: 'RUB',
      createdAt: DateTime.utc(2026, 11, 1),
      updatedAt: DateTime.utc(2026, 11, 1),
    );
    final service = BudgetService(
      FakeTransactionRepository(const []),
      AmountConverter(FakeCurrencyRepository()),
    );

    await expectLater(
      service.summary(budget),
      throwsA(isA<ValidationFailure>()),
    );
  });
}
