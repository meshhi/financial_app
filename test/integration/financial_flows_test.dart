import 'package:drift/native.dart';
import 'package:finance_app/core/database/app_database.dart';
import 'package:finance_app/core/domain/account_role.dart';
import 'package:finance_app/core/domain/exchange_rate.dart';
import 'package:finance_app/core/domain/money.dart';
import 'package:finance_app/core/domain/posting_effect.dart';
import 'package:finance_app/core/domain/transaction_kind.dart';
import 'package:finance_app/core/services/id_generator.dart';
import 'package:finance_app/core/services/ledger.dart';
import 'package:finance_app/features/accounts/data/account_repository_impl.dart';
import 'package:finance_app/features/accounts/domain/account.dart';
import 'package:finance_app/features/categories/data/category_repository_impl.dart';
import 'package:finance_app/features/categories/domain/category.dart';
import 'package:finance_app/features/transactions/data/transaction_repository_impl.dart';
import 'package:finance_app/features/transactions/domain/transaction_draft.dart';
import 'package:finance_app/features/transactions/domain/transaction_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// Сквозные сценарии на реальной схеме Drift. Эмулятор не требуется.
void main() {
  late AppDatabase db;
  late AccountRepositoryImpl accounts;
  late TransactionRepositoryImpl transactions;
  late TransactionService service;
  late String spaceId;
  late String accountId;
  late String categoryId;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    accounts = AccountRepositoryImpl(db);
    transactions = TransactionRepositoryImpl(db);
    service = TransactionService(
      accounts: accounts,
      transactions: transactions,
      ids: const IdGenerator(),
      clock: () => DateTime.utc(2026, 11, 28, 12),
      ledger: const Ledger(),
    );
    spaceId = (await db.select(db.spaces).get()).single.id;

    final now = DateTime.utc(2026, 11, 1);
    accountId = 'account-main';
    await accounts.upsert(
      Account(
        id: accountId,
        spaceId: spaceId,
        name: 'Основной',
        type: AccountType.bank,
        currencyCode: 'RUB',
        initialBalanceMinor: BigInt.from(100000),
        createdAt: now,
        updatedAt: now,
      ),
    );
    categoryId = 'category-food';
    await CategoryRepositoryImpl(db).upsert(
      Category(
        id: categoryId,
        spaceId: spaceId,
        name: 'Продукты',
        kind: TransactionKind.expense,
        createdAt: now,
        updatedAt: now,
      ),
    );
  });

  tearDown(() async {
    await db.close();
  });

  Future<BigInt> balance() async {
    final rows = await accounts.watchWithBalances(spaceId: spaceId).first;
    return rows.single.balanceMinor;
  }

  TransactionDraft draft({
    required TransactionKind kind,
    required BigInt minor,
    String currencyCode = 'RUB',
    ExactRate? rate,
  }) {
    return TransactionDraft(
      kind: kind,
      spaceId: spaceId,
      sourceAccountId: accountId,
      sourceAmount: Money(minor, currencyCode),
      categoryId: kind == TransactionKind.expense ? categoryId : null,
      occurredAt: DateTime.utc(2026, 11, 28, 12),
      rate: rate,
    );
  }

  test('создание операции меняет баланс и создаёт проводку', () async {
    await service.record(
      draft(kind: TransactionKind.expense, minor: BigInt.from(15000)),
      kind: TransactionKind.expense,
    );

    expect(await balance(), BigInt.from(85000));
    final records = await transactions.getAll();
    expect(records, hasLength(1));
    expect(records.single.postings, hasLength(1));
    expect(records.single.postings.single.effect, PostingEffect.decrease);
    expect(records.single.postings.single.amountMinor, BigInt.from(15000));
  });

  test(
    'редактирование и удаление операции атомарно пересоздают проводки',
    () async {
      await service.record(
        draft(kind: TransactionKind.income, minor: BigInt.from(10000)),
        kind: TransactionKind.income,
      );
      final id = (await transactions.getAll()).single.id;
      expect(await balance(), BigInt.from(110000));

      await service.edit(
        id,
        draft(kind: TransactionKind.income, minor: BigInt.from(25000)),
      );
      final edited = await transactions.getAll();
      expect(edited, hasLength(1));
      expect(edited.single.id, id);
      expect(await balance(), BigInt.from(125000));

      await service.delete(id);
      expect(await transactions.getAll(), isEmpty);
      expect(await balance(), BigInt.from(100000));
    },
  );

  test('конвертированная операция сохраняет исходную сумму и курс', () async {
    final rate = ExactRate(
      fromCode: 'USD',
      toCode: 'RUB',
      value: BigInt.from(90),
      scale: 0,
    );
    await service.record(
      draft(
        kind: TransactionKind.expense,
        minor: BigInt.from(1000),
        currencyCode: 'USD',
        rate: rate,
      ),
      kind: TransactionKind.expense,
    );

    final record = (await transactions.getAll()).single;
    expect(record.sourceCurrencyCode, 'USD');
    expect(record.rateValue, BigInt.from(90));
    expect(record.rateScale, 0);
    expect(record.postings.single.amountMinor, BigInt.from(90000));
    expect(record.postings.single.sourceAmountMinor, BigInt.from(1000));
    expect(record.postings.single.sourceCurrencyCode, 'USD');
    expect(await balance(), BigInt.from(10000));

    await service.edit(
      record.id,
      draft(
        kind: TransactionKind.expense,
        minor: BigInt.from(1000),
        currencyCode: 'USD',
        rate: rate,
      ),
    );
    final edited = (await transactions.getAll()).single;
    expect(edited.postings.single.amountMinor, BigInt.from(90000));
    expect(await balance(), BigInt.from(10000));
  });

  test('перевод между счетами не меняет суммарный баланс', () async {
    final now = DateTime.utc(2026, 11, 1);
    final targetId = 'account-savings';
    await accounts.upsert(
      Account(
        id: targetId,
        spaceId: spaceId,
        name: 'Накопления',
        type: AccountType.savings,
        currencyCode: 'RUB',
        initialBalanceMinor: BigInt.zero,
        createdAt: now,
        updatedAt: now,
      ),
    );

    await service.record(
      TransactionDraft(
        kind: TransactionKind.transfer,
        spaceId: spaceId,
        sourceAccountId: accountId,
        targetAccountId: targetId,
        sourceAmount: Money(BigInt.from(20000), 'RUB'),
        targetAmount: Money(BigInt.from(20000), 'RUB'),
        occurredAt: DateTime.utc(2026, 11, 28, 12),
      ),
      kind: TransactionKind.transfer,
    );

    final rows = await accounts.watchWithBalances(spaceId: spaceId).first;
    final byId = {for (final row in rows) row.account.id: row.balanceMinor};
    expect(byId[accountId], BigInt.from(80000));
    expect(byId[targetId], BigInt.from(20000));
    expect(
      byId.values.fold(BigInt.zero, (sum, value) => sum + value),
      BigInt.from(100000),
    );
  });
}
