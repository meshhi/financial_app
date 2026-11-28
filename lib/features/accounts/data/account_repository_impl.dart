import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/domain/posting.dart';
import '../../../core/services/ledger.dart';
import '../domain/account.dart';
import '../domain/account_repository.dart';

class AccountRepositoryImpl implements AccountRepository {
  AccountRepositoryImpl(this._db) : _ledger = const Ledger();

  final AppDatabase _db;
  final Ledger _ledger;

  @override
  Stream<List<Account>> watchAll({String? spaceId}) {
    final query = _db.select(_db.accounts)
      ..where((a) => a.isArchived.equals(false));
    if (spaceId != null) {
      query.where((a) => a.spaceId.equals(spaceId));
    }
    return query.map(_mapRow).watch();
  }

  @override
  Future<List<Account>> getAll() =>
      _db.select(_db.accounts).get().then((rows) => rows.map(_mapRow).toList());

  @override
  Future<Account?> findById(String id) async {
    final row = await (_db.select(
      _db.accounts,
    )..where((a) => a.id.equals(id))).getSingleOrNull();
    return row == null ? null : _mapRow(row);
  }

  @override
  Future<void> upsert(Account account) async {
    await _db
        .into(_db.accounts)
        .insertOnConflictUpdate(
          AccountsCompanion.insert(
            id: account.id,
            spaceId: account.spaceId,
            name: account.name,
            type: account.type,
            currencyCode: account.currencyCode,
            initialBalanceMinor: account.initialBalanceMinor,
            note: Value(account.note),
            isArchived: Value(account.isArchived),
            createdAt: account.createdAt,
            updatedAt: account.updatedAt,
          ),
        );
  }

  @override
  Future<void> archive(String id) async {
    await (_db.update(_db.accounts)..where((a) => a.id.equals(id))).write(
      AccountsCompanion(
        isArchived: const Value(true),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  @override
  Stream<List<AccountBalance>> watchWithBalances({String? spaceId}) async* {
    await for (final accounts in watchAll(spaceId: spaceId)) {
      final balances = <AccountBalance>[];
      for (final account in accounts) {
        final postings = await (_db.select(
          _db.postings,
        )..where((p) => p.accountId.equals(account.id))).get();
        balances.add(
          AccountBalance(
            account,
            _ledger.balanceFor(
              accountId: account.id,
              initialMinor: account.initialBalanceMinor,
              accountType: account.type,
              postings: postings.map(_mapPostingRow).toList(),
            ),
          ),
        );
      }
      yield balances;
    }
  }
}

Account _mapRow(AccountRow row) => Account(
  id: row.id,
  spaceId: row.spaceId,
  name: row.name,
  type: row.type,
  currencyCode: row.currencyCode,
  initialBalanceMinor: row.initialBalanceMinor,
  note: row.note,
  isArchived: row.isArchived,
  createdAt: row.createdAt,
  updatedAt: row.updatedAt,
);

Posting _mapPostingRow(PostingRow row) => Posting(
  id: row.id,
  transactionId: row.transactionId,
  accountId: row.accountId,
  amountMinor: row.amountMinor,
  effect: row.effect,
  currencyCode: row.currencyCode,
  sourceAmountMinor: row.sourceAmountMinor == null
      ? null
      : BigInt.parse(row.sourceAmountMinor!),
  sourceCurrencyCode: row.sourceCurrencyCode,
);
