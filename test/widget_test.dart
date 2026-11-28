import 'dart:async';

import 'package:finance_app/features/accounts/accounts.dart';
import 'package:finance_app/features/categories/categories.dart';
import 'package:finance_app/features/currencies/currencies.dart';
import 'package:finance_app/features/transactions/transactions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

class _PublicApiProbe extends ConsumerWidget {
  const _PublicApiProbe();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currencies = ref.watch(currenciesProvider);
    final balances = ref.watch(accountBalancesProvider);
    final categories = ref.watch(categoriesProvider);
    final transactions = ref.watch(transactionsProvider);

    return Text(
      '${currencies.value?.length ?? 0}:'
      '${balances.value?.length ?? 0}:'
      '${categories.value?.length ?? 0}:'
      '${transactions.value?.length ?? 0}:'
      '${digitsFor(currencies, 'JPY')}',
    );
  }
}

void main() {
  testWidgets('публичное API фич предоставляет данные через провайдеры', (
    tester,
  ) async {
    const yen = Currency(
      code: 'JPY',
      name: 'Йена',
      symbol: '¥',
      decimalDigits: 0,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currenciesProvider.overrideWith((ref) => Stream.value(const [yen])),
          accountBalancesProvider.overrideWith(
            (ref) => Stream.value(<AccountBalance>[]),
          ),
          categoriesProvider.overrideWith((ref) => Stream.value(<Category>[])),
          transactionsProvider.overrideWith(
            (ref) => Stream.value(<TransactionRecord>[]),
          ),
        ],
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: _PublicApiProbe(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1:0:0:0:0'), findsOneWidget);
  });
}
