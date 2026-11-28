import '../../../core/domain/exchange_rate.dart';
import '../../../core/domain/finance_failure.dart';
import 'currency_repository.dart';

/// Приводит сумму к валюте отчета, используя исторический курс операции
/// или актуальный справочный курс.
class AmountConverter {
  const AmountConverter(this._currencies);

  final CurrencyRepository _currencies;

  Future<BigInt> toCurrency({
    required BigInt minor,
    required String from,
    required String to,
    ExactRate? operationRate,
  }) async {
    if (from == to) {
      return minor;
    }
    if (operationRate != null &&
        operationRate.fromCode == from &&
        operationRate.toCode == to) {
      return operationRate.convertMinor(minor);
    }
    final reference = await _currencies.referenceRate(from, to);
    if (reference == null) {
      throw CurrencyMismatchFailure('Нет курса $from → $to для суммы $minor');
    }
    return reference.convertMinor(minor);
  }
}
