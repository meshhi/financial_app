enum TransactionKind { income, expense, transfer }

extension TransactionKindX on TransactionKind {
  String get label => switch (this) {
    TransactionKind.income => 'Доход',
    TransactionKind.expense => 'Расход',
    TransactionKind.transfer => 'Перевод',
  };
}
