import 'package:finance_app/app/di.dart';
import 'package:finance_app/core/domain/finance_failure.dart';
import 'package:finance_app/features/budgets/presentation/budgets_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_repositories.dart';

void main() {
  test('несуществующий бюджет возвращает NotFoundFailure', () async {
    final container = ProviderContainer(
      overrides: [
        budgetRepositoryProvider.overrideWithValue(
          FakeBudgetRepository(const []),
        ),
      ],
    );
    addTearDown(container.dispose);
    final subscription = container.listen(
      budgetSummaryProvider('missing'),
      (_, _) {},
    );
    addTearDown(subscription.close);

    await container.pump();

    final state = container.read(budgetSummaryProvider('missing'));
    expect(state.hasError, isTrue);
    expect(state.error, isA<NotFoundFailure>());
  });
}
