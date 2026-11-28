import '../../../core/domain/account_role.dart';

class Account {
  final String id;
  final String spaceId;
  final String name;
  final AccountType type;
  final String currencyCode;
  final BigInt initialBalanceMinor;
  final String? note;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Account({
    required this.id,
    required this.spaceId,
    required this.name,
    required this.type,
    required this.currencyCode,
    required this.initialBalanceMinor,
    this.note,
    this.isArchived = false,
    required this.createdAt,
    required this.updatedAt,
  });

  Account copyWith({
    String? name,
    AccountType? type,
    String? currencyCode,
    BigInt? initialBalanceMinor,
    String? note,
    bool? isArchived,
    DateTime? updatedAt,
  }) {
    return Account(
      id: id,
      spaceId: spaceId,
      name: name ?? this.name,
      type: type ?? this.type,
      currencyCode: currencyCode ?? this.currencyCode,
      initialBalanceMinor: initialBalanceMinor ?? this.initialBalanceMinor,
      note: note,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class AccountBalance {
  final Account account;
  final BigInt balanceMinor;

  const AccountBalance(this.account, this.balanceMinor);
}
