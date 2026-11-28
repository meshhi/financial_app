import 'transaction_record.dart';

abstract class TransactionRepository {
  Stream<List<TransactionRecord>> watchAll({String? spaceId, int? limit});

  Future<List<TransactionRecord>> getAll();

  Future<TransactionRecord?> findById(String id);

  Future<List<TransactionRecord>> findBetween(
    DateTime from,
    DateTime to, {
    String? spaceId,
    String? categoryId,
  });

  Future<bool> existsOccurrence(String occurrenceKey);

  Future<void> replace(TransactionRecord record);

  Future<void> delete(String id);
}
