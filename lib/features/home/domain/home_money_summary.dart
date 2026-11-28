/// Сводка для Hero и карточек Your Money.
class HomeMoneySummary {
  const HomeMoneySummary({
    required this.currencyCode,
    required this.decimalDigits,
    required this.totalBalanceMinor,
    required this.incomeMinor,
    required this.expenseMinor,
    this.unconvertedAccountCount = 0,
    this.unconvertedTransactionCount = 0,
  });

  final String currencyCode;
  final int decimalDigits;
  final BigInt totalBalanceMinor;
  final BigInt incomeMinor;
  final BigInt expenseMinor;

  /// Счета и операции, для которых нет курса к валюте отчета.
  final int unconvertedAccountCount;
  final int unconvertedTransactionCount;

  BigInt get netFlowMinor => incomeMinor - expenseMinor;

  bool get hasConversionGaps =>
      unconvertedAccountCount > 0 || unconvertedTransactionCount > 0;
}
