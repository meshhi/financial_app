import 'package:finance_app/app/di.dart';
import 'package:finance_app/core/domain/account_role.dart';
import 'package:finance_app/core/domain/posting.dart';
import 'package:finance_app/core/domain/posting_effect.dart';
import 'package:finance_app/core/domain/transaction_kind.dart';
import 'package:finance_app/design_system/design_system.dart';
import 'package:finance_app/features/accounts/accounts.dart';
import 'package:finance_app/features/categories/categories.dart';
import 'package:finance_app/features/currencies/currencies.dart';
import 'package:finance_app/features/settings/domain/app_settings.dart';
import 'package:finance_app/features/transactions/domain/transaction_record.dart';
import 'package:finance_app/features/transactions/presentation/transaction_editor_screen.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/fake_repositories.dart';
import '../../../support/fake_services.dart';
import '../../../support/home_test_support.dart';
import '../../../support/screen_test_support.dart';

const usd = Currency(
  code: 'USD',
  name: 'Доллар США',
  symbol: r'$',
  decimalDigits: 2,
);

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

final convertedExpense = TransactionRecord(
  id: 'transaction-converted',
  spaceId: 'space-1',
  kind: TransactionKind.expense,
  occurredAt: DateTime.utc(2026, 11, 28, 13),
  sourceCurrencyCode: 'USD',
  rateValue: BigInt.from(90),
  rateScale: 0,
  createdAt: DateTime.utc(2026, 11, 28, 13),
  updatedAt: DateTime.utc(2026, 11, 28, 13),
  postings: [
    Posting(
      id: 'posting-1',
      transactionId: 'transaction-converted',
      accountId: rubAccount.id,
      amountMinor: BigInt.from(90000),
      effect: PostingEffect.decrease,
      currencyCode: 'RUB',
      sourceAmountMinor: BigInt.from(1000),
      sourceCurrencyCode: 'USD',
    ),
  ],
);

List<Override> _overrides({
  String? activeSpaceId,
  TransactionRecord? record,
  FakeTransactionService? service,
}) {
  return [
    settingsRepositoryProvider.overrideWithValue(
      FakeSettingsRepository(
        initial: AppSettings(
          defaultCurrency: 'RUB',
          themeMode: ThemeModeSetting.light,
          locale: 'ru',
          activeSpaceId: activeSpaceId,
        ),
      ),
    ),
    clockProvider.overrideWithValue(() => fixedNow),
    currenciesProvider.overrideWith(
      (ref) => Stream<List<Currency>>.value([rub, usd]),
    ),
    accountBalancesProvider.overrideWith((ref) async* {
      yield [AccountBalance(rubAccount, BigInt.zero)];
    }),
    categoriesProvider.overrideWith(
      (ref) => Stream<List<Category>>.value(const []),
    ),
    transactionRepositoryProvider.overrideWithValue(
      FakeTransactionRepository(record == null ? const [] : [record]),
    ),
    transactionServiceProvider.overrideWithValue(
      service ??
          FakeTransactionService(
            repository: FakeTransactionRepository(const []),
          ),
    ),
  ];
}

Future<void> _pumpEditor(
  WidgetTester tester, {
  required List<Override> overrides,
  String? transactionId,
}) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    buildRoutedScreenApp(
      child: TransactionEditorScreen(transactionId: transactionId),
      overrides: overrides,
      initialLocation: '/transactions/new',
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('сохранение без финансового пространства показывает ошибку', (
    tester,
  ) async {
    final service = FakeTransactionService(
      repository: FakeTransactionRepository(const []),
    );
    await _pumpEditor(tester, overrides: _overrides(service: service));

    await tester.enterText(find.byType(TextField).first, '100');
    await tester.tap(find.byType(AppPrimaryButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Финансовое пространство не создано'), findsOneWidget);
    expect(service.lastDraft, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('отрицательная сумма операции не сохраняется', (tester) async {
    final service = FakeTransactionService(
      repository: FakeTransactionRepository(const []),
    );
    await _pumpEditor(
      tester,
      overrides: _overrides(activeSpaceId: 'space-1', service: service),
    );

    await tester.enterText(find.byType(TextField).first, '-1');
    await tester.tap(find.byType(AppPrimaryButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Сумма должна быть больше нуля'), findsOneWidget);
    expect(service.lastDraft, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('редактирование конвертированной операции сохраняет курс', (
    tester,
  ) async {
    final service = FakeTransactionService(
      repository: FakeTransactionRepository([convertedExpense]),
    );
    await _pumpEditor(
      tester,
      overrides: _overrides(
        activeSpaceId: 'space-1',
        record: convertedExpense,
        service: service,
      ),
      transactionId: convertedExpense.id,
    );

    expect(
      find.byWidgetPredicate(
        (widget) => widget is TextField && widget.controller?.text == '10,00',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byType(AppPrimaryButton));
    await tester.pumpAndSettle();

    expect(service.editedId, convertedExpense.id);
    final draft = service.lastDraft!;
    expect(draft.sourceAmount.minorAmount, BigInt.from(1000));
    expect(draft.sourceAmount.currencyCode, 'USD');
    expect(draft.rate?.fromCode, 'USD');
    expect(draft.rate?.toCode, 'RUB');
    expect(draft.rate?.value, BigInt.from(90));
    expect(draft.rate?.scale, 0);
    expect(tester.takeException(), isNull);
  });
}
