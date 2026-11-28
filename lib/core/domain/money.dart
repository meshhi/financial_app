import 'exchange_rate.dart';

/// Денежная сумма в минимальных денежных единицах с явно указанной валютой.
class Money {
  final BigInt minorAmount;
  final String currencyCode;

  const Money(this.minorAmount, this.currencyCode);

  factory Money.zero(String currencyCode) => Money(BigInt.zero, currencyCode);

  bool get isZero => minorAmount == BigInt.zero;

  Money operator +(Money other) {
    _checkSameCurrency(other);
    return Money(minorAmount + other.minorAmount, currencyCode);
  }

  Money operator -(Money other) {
    _checkSameCurrency(other);
    return Money(minorAmount - other.minorAmount, currencyCode);
  }

  Money get abs => Money(minorAmount.abs(), currencyCode);

  Money convertedWith(ExactRate rate) => rate.convert(this);

  void _checkSameCurrency(Money other) {
    if (currencyCode != other.currencyCode) {
      throw ArgumentError(
        'Нельзя складывать суммы в $currencyCode и ${other.currencyCode} без конвертации',
      );
    }
  }

  @override
  bool operator ==(Object other) =>
      other is Money &&
      other.minorAmount == minorAmount &&
      other.currencyCode == currencyCode;

  @override
  int get hashCode => Object.hash(minorAmount, currencyCode);

  @override
  String toString() => '$minorAmount $currencyCode';
}
