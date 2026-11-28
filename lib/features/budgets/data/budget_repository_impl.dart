import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/budget.dart';
import '../domain/budget_repository.dart';

class BudgetRepositoryImpl implements BudgetRepository {
  BudgetRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Stream<List<Budget>> watchForMonth(String spaceId, String periodMonth) =>
      (_db.select(_db.budgets)..where(
            (b) =>
                b.spaceId.equals(spaceId) & b.periodMonth.equals(periodMonth),
          ))
          .map(_mapRow)
          .watch();

  @override
  Future<List<Budget>> getAll() =>
      _db.select(_db.budgets).get().then((rows) => rows.map(_mapRow).toList());

  @override
  Future<void> upsert(Budget budget) async {
    await _db
        .into(_db.budgets)
        .insertOnConflictUpdate(
          BudgetsCompanion.insert(
            id: budget.id,
            spaceId: budget.spaceId,
            categoryId: Value(budget.categoryId),
            periodMonth: budget.periodMonth,
            amountMinor: budget.amountMinor,
            currencyCode: budget.currencyCode,
            createdAt: budget.createdAt,
            updatedAt: budget.updatedAt,
          ),
        );
  }

  @override
  Future<void> delete(String id) async {
    await (_db.delete(_db.budgets)..where((b) => b.id.equals(id))).go();
  }
}

Budget _mapRow(BudgetRow row) => Budget(
  id: row.id,
  spaceId: row.spaceId,
  categoryId: row.categoryId,
  periodMonth: row.periodMonth,
  amountMinor: row.amountMinor,
  currencyCode: row.currencyCode,
  createdAt: row.createdAt,
  updatedAt: row.updatedAt,
);
