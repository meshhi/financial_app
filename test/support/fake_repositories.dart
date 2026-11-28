import 'package:finance_app/features/budgets/domain/budget.dart';
import 'package:finance_app/features/budgets/domain/budget_repository.dart';
import 'package:finance_app/features/categories/categories.dart';
import 'package:finance_app/features/categories/domain/category_repository.dart';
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

/// Репозиторий категорий с фиксированным набором записей для unit-тестов.
class FakeCategoryRepository implements CategoryRepository {
  FakeCategoryRepository(this.items);

  final List<Category> items;

  @override
  Stream<List<Category>> watchAll({String? spaceId}) => Stream.value(items);

  @override
  Future<List<Category>> getAll() async => items;

  @override
  Future<Category?> findById(String id) async =>
      items.where((category) => category.id == id).firstOrNull;

  @override
  Future<void> upsert(Category category) async {}

  @override
  Future<void> delete(String id) async {}
}

/// Репозиторий бюджетов с фиксированным набором записей для widget-тестов.
class FakeBudgetRepository implements BudgetRepository {
  FakeBudgetRepository(this.items);

  final List<Budget> items;

  @override
  Stream<List<Budget>> watchForMonth(String spaceId, String periodMonth) =>
      Stream.value(
        items.where((budget) => budget.periodMonth == periodMonth).toList(),
      );

  @override
  Future<List<Budget>> getAll() async => items;

  @override
  Future<void> upsert(Budget budget) async {}

  @override
  Future<void> delete(String id) async {}
}
