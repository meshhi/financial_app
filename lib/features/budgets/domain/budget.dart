class Budget {
  final String id;
  final String spaceId;
  final String? categoryId;
  final String periodMonth;
  final BigInt amountMinor;
  final String currencyCode;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Budget({
    required this.id,
    required this.spaceId,
    this.categoryId,
    required this.periodMonth,
    required this.amountMinor,
    required this.currencyCode,
    required this.createdAt,
    required this.updatedAt,
  });
}

class BudgetSummary {
  final Budget budget;
  final BigInt spentMinor;
  final BigInt remainingMinor;

  const BudgetSummary(this.budget, this.spentMinor, this.remainingMinor);
}
