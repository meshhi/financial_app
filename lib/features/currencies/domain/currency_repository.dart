import '../../../core/domain/exchange_rate.dart';
import 'currency.dart';

abstract class CurrencyRepository {
  Stream<List<Currency>> watchAll();
  Future<List<Currency>> getAll();
  Future<Currency?> find(String code);
  Future<ExactRate?> referenceRate(String from, String to);
  Future<void> upsertReferenceRate(ExactRate rate);
}
