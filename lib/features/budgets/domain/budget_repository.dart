import 'budget.dart';

abstract class BudgetRepository {
  Stream<List<Budget>> watchForMonth(String spaceId, String periodMonth);
  Future<List<Budget>> getAll();
  Future<void> upsert(Budget budget);
  Future<void> delete(String id);
}
