import 'package:finance_app/app/di.dart';
import 'package:finance_app/core/domain/account_role.dart';
import 'package:finance_app/core/domain/posting.dart';
import 'package:finance_app/core/domain/posting_effect.dart';
import 'package:finance_app/core/domain/transaction_kind.dart';
import 'package:finance_app/design_system/design_system.dart';
import 'package:finance_app/features/accounts/accounts.dart';
import 'package:finance_app/features/currencies/currencies.dart';
import 'package:finance_app/features/transactions/domain/transaction_record.dart';
import 'package:finance_app/features/transactions/presentation/transactions_screen.dart';
import 'package:finance_app/shared/formatters/money_formatter.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/fake_repositories.dart';
import '../../../support/home_test_support.dart';
import '../../../support/screen_test_support.dart';

final rubAccount = Account(
  id: 'account-rub',
  spaceId: 'space-1',
  name: 'Основной',
  type: AccountType.bank,
  currencyCode: 'RUB',
  initialBalanceMinor: BigInt.zero,
  createdAt: DateTime.utc(2026, 1, 1),
  updatedAt: DateTime.utc(2026, 1, 1),
);

TransactionRecord _record(String id, TransactionKind kind, int minor) {
  return TransactionRecord(
    id: id,
    spaceId: 'space-1',
    kind: kind,
    occurredAt: DateTime.utc(2026, 11, 29, 12),
    createdAt: DateTime.utc(2026, 11, 29, 12),
    updatedAt: DateTime.utc(2026, 11, 29, 12),
    postings: [
      Posting(
        id: 'posting-$id',
        transactionId: id,
        accountId: rubAccount.id,
        amountMinor: BigInt.from(minor),
        effect: kind == TransactionKind.income
            ? PostingEffect.increase
            : PostingEffect.decrease,
        currencyCode: 'RUB',
      ),
    ],
  );
}

List<Override> _overrides(List<TransactionRecord> records) => [
  transactionRepositoryProvider.overrideWithValue(
    FakeTransactionRepository(records),
  ),
  currenciesProvider.overrideWith((ref) => Stream.value([rub])),
  accountBalancesProvider.overrideWith((ref) async* {
    yield [AccountBalance(rubAccount, BigInt.zero)];
  }),
];

String _amount(int minor) =>
    formatMinor(BigInt.from(minor), 'RUB', 2, locale: 'ru');

Future<void> _pumpScreen(WidgetTester tester, List<Override> overrides) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    buildRoutedScreenApp(
      child: const TransactionsScreen(),
      overrides: overrides,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('сумма операций отображается со знаком, а не с текстом функции', (
    tester,
  ) async {
    final records = [
      _record('income', TransactionKind.income, 500000),
      _record('expense', TransactionKind.expense, 40000),
      _record('transfer', TransactionKind.transfer, 2000),
    ];
    await _pumpScreen(tester, _overrides(records));

    expect(find.text('+${_amount(500000)}'), findsOneWidget);
    expect(find.text('−${_amount(40000)}'), findsOneWidget);
    expect(find.text(_amount(2000)), findsOneWidget);
    expect(find.textContaining('Closure'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('операция без проводок не показывает знак и не падает', (
    tester,
  ) async {
    final empty = TransactionRecord(
      id: 'empty',
      spaceId: 'space-1',
      kind: TransactionKind.expense,
      occurredAt: DateTime.utc(2026, 11, 29, 12),
      createdAt: DateTime.utc(2026, 11, 29, 12),
      updatedAt: DateTime.utc(2026, 11, 29, 12),
      postings: const [],
    );
    await _pumpScreen(tester, _overrides([empty]));

    expect(find.textContaining('Closure'), findsNothing);
    expect(find.byType(TransactionListItem), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
