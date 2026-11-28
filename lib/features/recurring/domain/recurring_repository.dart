import 'recurring_rule.dart';

abstract class RecurringRepository {
  Stream<List<RecurringRule>> watchAll({String? spaceId});
  Future<List<RecurringRule>> getAll();
  Future<List<RecurringRule>> due(DateTime now);
  Future<RecurringRule?> findById(String id);
  Future<void> upsert(RecurringRule rule);
  Future<void> delete(String id);
}
