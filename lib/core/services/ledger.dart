import '../domain/account_role.dart';
import '../domain/finance_failure.dart';
import '../domain/posting.dart';
import '../domain/posting_effect.dart';
import '../domain/transaction_kind.dart';

/// Единый механизм расчета остатков и проверки финансовых инвариантов.
class Ledger {
  const Ledger();

  /// Баланс счета в минимальных денежных единицах.
  ///
  /// Для активов положительный остаток означает принадлежащее пользователю имущество,
  /// для обязательств положительный остаток означает сумму долга.
  BigInt balanceFor({
    required String accountId,
    required BigInt initialMinor,
    required AccountType accountType,
    required Iterable<Posting> postings,
  }) {
    var result = initialMinor;
    final polarity = accountType.polarity;
    for (final posting in postings) {
      if (posting.accountId != accountId) {
        continue;
      }
      result +=
          BigInt.from(posting.effect.value * polarity) * posting.amountMinor;
    }
    return result;
  }

  /// Проверяет состав проводок для операции.
  void validate(TransactionKind kind, List<Posting> postings) {
    if (postings.isEmpty) {
      throw const InvariantFailure(
        'У операции должна быть хотя бы одна проводка',
      );
    }
    if (postings.any((p) => p.amountMinor <= BigInt.zero)) {
      throw const InvariantFailure('Сумма проводки должна быть положительной');
    }
    switch (kind) {
      case TransactionKind.income:
      case TransactionKind.expense:
        if (postings.length != 1) {
          throw const InvariantFailure(
            'Доход и расход имеют ровно одну проводку',
          );
        }
      case TransactionKind.transfer:
        if (postings.length != 2) {
          throw const InvariantFailure('Перевод имеет ровно две проводки');
        }
        if (postings[0].accountId == postings[1].accountId) {
          throw const InvariantFailure(
            'Перевод между одним и тем же счетом запрещен',
          );
        }
    }
  }
}
