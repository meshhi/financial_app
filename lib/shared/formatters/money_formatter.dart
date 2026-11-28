import '../../core/domain/money.dart';

/// Форматирует сумму без применения double и без потери точности.
String formatMoney(Money money, int decimalDigits) {
  final negative = money.minorAmount.isNegative;
  final digits = money.minorAmount.abs().toString().padLeft(
    decimalDigits + 1,
    '0',
  );
  final integerPart = decimalDigits == 0
      ? digits
      : digits.substring(0, digits.length - decimalDigits);
  final fractionPart = decimalDigits == 0
      ? ''
      : digits.substring(digits.length - decimalDigits);
  final grouped = _group(integerPart);
  final fraction = decimalDigits == 0 ? '' : ',$fractionPart';
  return '${negative ? '-' : ''}$grouped$fraction ${money.currencyCode}';
}

String formatMinor(BigInt minor, String currencyCode, int decimalDigits) =>
    formatMoney(Money(minor, currencyCode), decimalDigits);

/// Разбирает строку вида "1 234,56" в минимальные денежные единицы.
BigInt parseAmount(String input, int decimalDigits) {
  final normalized = input
      .trim()
      .replaceAll(RegExp(r'\s| '), '')
      .replaceAll(',', '.');
  if (normalized.isEmpty) {
    throw const FormatException('Введите сумму');
  }
  final dot = normalized.indexOf('.');
  final integerPart = dot == -1 ? normalized : normalized.substring(0, dot);
  var fractionPart = dot == -1 ? '' : normalized.substring(dot + 1);
  if (fractionPart.length > decimalDigits) {
    throw FormatException('Слишком много знаков после запятой для валюты');
  }
  fractionPart = fractionPart.padRight(decimalDigits, '0');
  final digits = '$integerPart$fractionPart';
  final value = BigInt.tryParse(digits);
  if (value == null) {
    throw FormatException('Некорректная сумма: $input');
  }
  return value;
}

String _group(String digits) {
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write(' ');
    }
    buffer.write(digits[i]);
  }
  return buffer.toString();
}
