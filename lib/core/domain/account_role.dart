// Тип счета определяет, как сумма влияет на чистую стоимость пользователя.
enum AccountType {
  cash,
  bank,
  savings,
  creditCard,
  debtOwedByMe,
  debtOwedToMe,
  other,
}

enum AccountRole { asset, liability }

extension AccountTypeX on AccountType {
  AccountRole get role => switch (this) {
    AccountType.creditCard || AccountType.debtOwedByMe => AccountRole.liability,
    _ => AccountRole.asset,
  };

  /// +1 для активов, -1 для обязательств.
  int get polarity => role == AccountRole.asset ? 1 : -1;

  String get label => switch (this) {
    AccountType.cash => 'Наличные',
    AccountType.bank => 'Банковский счет',
    AccountType.savings => 'Накопительный счет',
    AccountType.creditCard => 'Кредитная карта',
    AccountType.debtOwedByMe => 'Долг',
    AccountType.debtOwedToMe => 'Долг мне',
    AccountType.other => 'Другой счет',
  };
}
