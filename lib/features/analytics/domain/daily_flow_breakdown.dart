/// Агрегат доходов, расходов и чистого потока за один день периода отчёта.
class DailyFlowBreakdown {
  const DailyFlowBreakdown({
    required this.date,
    required this.incomeMinor,
    required this.expenseMinor,
    required this.netMinor,
    required this.currencyCode,
  });

  final DateTime date;
  final BigInt incomeMinor;
  final BigInt expenseMinor;
  final BigInt netMinor;
  final String currencyCode;

  @override
  bool operator ==(Object other) =>
      other is DailyFlowBreakdown &&
      other.date == date &&
      other.incomeMinor == incomeMinor &&
      other.expenseMinor == expenseMinor &&
      other.netMinor == netMinor &&
      other.currencyCode == currencyCode;

  @override
  int get hashCode =>
      Object.hash(date, incomeMinor, expenseMinor, netMinor, currencyCode);
}
