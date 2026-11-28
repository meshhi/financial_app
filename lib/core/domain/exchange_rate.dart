import 'money.dart';

/// Точный курс без использования double.
///
/// Значение курса хранится как value / 10^scale.
/// Например, курс 90.5 представления как value = 905, scale = 1.
class ExactRate {
  final String fromCode;
  final String toCode;
  final BigInt value;
  final int scale;

  ExactRate({
    required this.fromCode,
    required this.toCode,
    required this.value,
    required this.scale,
  }) : assert(scale >= 0 && scale <= 9, 'scale должен быть от 0 до 9'),
       assert(value > BigInt.zero, 'курс должен быть положительным');

  factory ExactRate.identity(String code) =>
      ExactRate(fromCode: code, toCode: code, value: BigInt.one, scale: 0);

  /// Разбирает десятичную строку вида "90.5" в точный курс.
  factory ExactRate.parse(
    String text, {
    required String from,
    required String to,
  }) {
    final normalized = text.trim().replaceAll(',', '.');
    if (normalized.isEmpty) {
      throw FormatException('Пустое значение курса');
    }
    final dot = normalized.indexOf('.');
    final integerPart = dot == -1 ? normalized : normalized.substring(0, dot);
    final fractionPart = dot == -1 ? '' : normalized.substring(dot + 1);
    if (fractionPart.length > 9) {
      throw FormatException('Слишком высокая точность курса');
    }
    final digits = '$integerPart$fractionPart';
    final value = BigInt.tryParse(digits);
    if (value == null || value <= BigInt.zero) {
      throw FormatException('Некорректное значение курса: $text');
    }
    return ExactRate(
      fromCode: from,
      toCode: to,
      value: value,
      scale: fractionPart.length,
    );
  }

  BigInt convertMinor(BigInt minor) {
    if (fromCode == toCode) {
      return minor;
    }
    final denominator = BigInt.from(10).pow(scale);
    return _divideHalfUp(minor * value, denominator);
  }

  Money convert(Money money) {
    if (money.currencyCode != fromCode) {
      throw ArgumentError(
        'Ожидалась валюта $fromCode, получена ${money.currencyCode}',
      );
    }
    return Money(convertMinor(money.minorAmount), toCode);
  }

  @override
  String toString() => '$fromCode/$toCode=${value.toString()}/10^$scale';

  static BigInt _divideHalfUp(BigInt numerator, BigInt denominator) {
    final isNegative = numerator.isNegative;
    final absolute = numerator.abs();
    final quotient = absolute ~/ denominator;
    final remainder = absolute % denominator;
    final rounded = remainder * BigInt.from(2) >= denominator
        ? quotient + BigInt.one
        : quotient;
    return isNegative ? -rounded : rounded;
  }
}
