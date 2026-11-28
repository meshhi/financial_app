sealed class FinanceFailure {
  const FinanceFailure(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

class ValidationFailure extends FinanceFailure {
  const ValidationFailure(super.message);
}

class CurrencyMismatchFailure extends FinanceFailure {
  const CurrencyMismatchFailure(super.message);
}

class InvariantFailure extends FinanceFailure {
  const InvariantFailure(super.message);
}

class NotFoundFailure extends FinanceFailure {
  const NotFoundFailure(super.message);
}

/// Активное финансовое пространство отсутствует или не было загружено.
class FinancialSpaceMissingFailure extends FinanceFailure {
  const FinancialSpaceMissingFailure()
    : super('Financial space is not created');
}
