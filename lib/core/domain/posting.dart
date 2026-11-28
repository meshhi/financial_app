import 'posting_effect.dart';

/// Финансовое движение, связанное с транзакцией.
///
/// [amountMinor] всегда положительный. Направление задается [effect].
class Posting {
  final String id;
  final String transactionId;
  final String accountId;
  final BigInt amountMinor;
  final PostingEffect effect;
  final String currencyCode;
  final BigInt? sourceAmountMinor;
  final String? sourceCurrencyCode;

  const Posting({
    required this.id,
    required this.transactionId,
    required this.accountId,
    required this.amountMinor,
    required this.effect,
    required this.currencyCode,
    this.sourceAmountMinor,
    this.sourceCurrencyCode,
  });

  @override
  String toString() =>
      'Posting($accountId, ${effect.label}, $amountMinor $currencyCode)';
}
