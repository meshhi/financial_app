import 'package:finance_app/features/accounts/accounts.dart';
import 'package:finance_app/features/accounts/domain/account_repository.dart';
import 'package:finance_app/features/budgets/domain/budget.dart';
import 'package:finance_app/features/budgets/domain/budget_repository.dart';
import 'package:finance_app/features/categories/categories.dart';
import 'package:finance_app/features/categories/domain/category_repository.dart';
import 'package:finance_app/features/recurring/domain/recurring_repository.dart';
import 'package:finance_app/features/recurring/domain/recurring_rule.dart';
import 'package:finance_app/features/transactions/transactions.dart';
import 'package:finance_app/features/transactions/domain/transaction_repository.dart';

/// Репозиторий операций с фиксированным набором записей для unit-тестов.
class FakeTransactionRepository implements TransactionRepository {
  FakeTransactionRepository(this.records);

  final List<TransactionRecord> records;

  @override
  Stream<List<TransactionRecord>> watchAll({String? spaceId, int? limit}) =>
      Stream.value(records);

  @override
  Future<List<TransactionRecord>> getAll() async => records;

  @override
  Future<TransactionRecord?> findById(String id) async =>
      records.where((record) => record.id == id).firstOrNull;

  @override
  Future<List<TransactionRecord>> findBetween(
    DateTime from,
    DateTime to, {
    String? spaceId,
    String? categoryId,
  }) async {
    return records.where((record) {
      if (spaceId != null && record.spaceId != spaceId) return false;
      if (categoryId != null && record.categoryId != categoryId) return false;
      return !record.occurredAt.isBefore(from) &&
          !record.occurredAt.isAfter(to);
    }).toList();
  }

  @override
  Future<bool> existsOccurrence(String occurrenceKey) async => false;

  @override
  Future<void> replace(TransactionRecord record) async {}

  @override
  Future<void> delete(String id) async {}
}

/// Репозиторий категорий с фиксированным набором записей для widget-тестов.
class FakeCategoryRepository implements CategoryRepository {
  FakeCategoryRepository(this.items, {this.upsertError});

  final List<Category> items;
  final Object? upsertError;
  final List<Category> saved = [];

  @override
  Stream<List<Category>> watchAll({String? spaceId}) => Stream.value(items);

  @override
  Future<List<Category>> getAll() async => items;

  @override
  Future<Category?> findById(String id) async =>
      items.where((category) => category.id == id).firstOrNull;

  @override
  Future<void> upsert(Category category) async {
    if (upsertError != null) throw upsertError!;
    saved.add(category);
  }

  @override
  Future<void> delete(String id) async {}
}

/// Репозиторий бюджетов с фиксированным набором записей для widget-тестов.
class FakeBudgetRepository implements BudgetRepository {
  FakeBudgetRepository(this.items, {this.upsertError});

  final List<Budget> items;
  final Object? upsertError;
  final List<Budget> saved = [];

  @override
  Stream<List<Budget>> watchForMonth(String spaceId, String periodMonth) =>
      Stream.value(
        items.where((budget) => budget.periodMonth == periodMonth).toList(),
      );

  @override
  Future<List<Budget>> getAll() async => items;

  @override
  Future<void> upsert(Budget budget) async {
    if (upsertError != null) throw upsertError!;
    saved.add(budget);
  }

  @override
  Future<void> delete(String id) async {}
}

/// Репозиторий счетов с фиксированным набором записей для widget-тестов.
class FakeAccountRepository implements AccountRepository {
  FakeAccountRepository(this.items, {this.upsertError});

  final List<Account> items;
  final Object? upsertError;
  final List<Account> saved = [];

  @override
  Stream<List<Account>> watchAll({String? spaceId}) => Stream.value(
    items.where((item) => spaceId == null || item.spaceId == spaceId).toList(),
  );

  @override
  Future<List<Account>> getAll() async => items;

  @override
  Future<Account?> findById(String id) async =>
      items.where((item) => item.id == id).firstOrNull;

  @override
  Future<void> upsert(Account account) async {
    if (upsertError != null) throw upsertError!;
    saved.add(account);
  }

  @override
  Future<void> archive(String id) async {}

  @override
  Stream<List<AccountBalance>> watchWithBalances({String? spaceId}) async* {
    await for (final accounts in watchAll(spaceId: spaceId)) {
      yield [
        for (final account in accounts)
          AccountBalance(account, account.initialBalanceMinor),
      ];
    }
  }
}

/// Репозиторий регулярных правил с управляемыми ошибками для widget-тестов.
class FakeRecurringRepository implements RecurringRepository {
  FakeRecurringRepository(this.items, {this.upsertError, this.dueError});

  final List<RecurringRule> items;
  final Object? upsertError;
  final Object? dueError;
  final List<RecurringRule> saved = [];

  @override
  Stream<List<RecurringRule>> watchAll({String? spaceId}) =>
      Stream.value(items);

  @override
  Future<List<RecurringRule>> getAll() async => items;

  @override
  Future<List<RecurringRule>> due(DateTime now) async {
    if (dueError != null) throw dueError!;
    return items
        .where((rule) => rule.isActive && !rule.nextRunAt.isAfter(now.toUtc()))
        .toList();
  }

  @override
  Future<RecurringRule?> findById(String id) async =>
      items.where((rule) => rule.id == id).firstOrNull;

  @override
  Future<void> upsert(RecurringRule rule) async {
    if (upsertError != null) throw upsertError!;
    saved.add(rule);
  }

  @override
  Future<void> delete(String id) async {}
}
