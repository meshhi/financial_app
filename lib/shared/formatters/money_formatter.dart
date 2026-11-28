import 'package:finance_app/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

import '../../core/domain/money.dart';

/// Причина ошибки разбора суммы: код используется в доменном слое, а текст
/// сообщения подставляется в UI через [AmountParseException.message].
enum AmountParseErrorCode { empty, tooManyDecimals, invalid }

class AmountParseException implements Exception {
  const AmountParseException(this.code, this.input);

  final AmountParseErrorCode code;
  final String input;

  String message(AppLocalizations l10n) => switch (code) {
    AmountParseErrorCode.empty => l10n.errorAmountEmpty,
    AmountParseErrorCode.tooManyDecimals => l10n.errorAmountTooManyDecimals,
    AmountParseErrorCode.invalid => l10n.errorAmountInvalid(input),
  };
}

/// Форматирует сумму без применения double и без потери точности.
///
/// Разделители берутся из `intl`, но целая часть по-прежнему собирается из
/// [BigInt], поэтому деньги никогда не проходят через плавающую точку.
String formatMoney(Money money, int decimalDigits, {String locale = 'ru'}) {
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
  final grouped = _group(integerPart, locale: locale);
  final fraction = decimalDigits == 0
      ? ''
      : '${_decimalSeparator(locale)}$fractionPart';
  return '${negative ? '-' : ''}$grouped$fraction ${money.currencyCode}';
}

String formatMinor(
  BigInt minor,
  String currencyCode,
  int decimalDigits, {
  String locale = 'ru',
}) => formatMoney(Money(minor, currencyCode), decimalDigits, locale: locale);

/// Разбирает строку вида "1 234,56" (`ru`) или "1,234.56" (`en`)
/// в минимальные денежные единицы.
BigInt parseAmount(String input, int decimalDigits, {String locale = 'ru'}) {
  final trimmed = input.trim();
  if (trimmed.isEmpty) {
    throw AmountParseException(AmountParseErrorCode.empty, input);
  }

  final decimalSeparator = _decimalSeparator(locale);
  final groupSeparator = _groupSeparator(locale);
  final normalized = trimmed
      .replaceAll(groupSeparator, '')
      .replaceAll('\u00A0', '')
      .replaceAll(' ', '')
      .replaceAll(decimalSeparator, '.');
  if (normalized.isEmpty) {
    throw AmountParseException(AmountParseErrorCode.empty, input);
  }

  final dot = normalized.indexOf('.');
  final integerPart = dot == -1 ? normalized : normalized.substring(0, dot);
  var fractionPart = dot == -1 ? '' : normalized.substring(dot + 1);
  if (fractionPart.length > decimalDigits) {
    throw AmountParseException(AmountParseErrorCode.tooManyDecimals, input);
  }
  fractionPart = fractionPart.padRight(decimalDigits, '0');
  final digits = '$integerPart$fractionPart';
  final value = BigInt.tryParse(digits);
  if (value == null) {
    throw AmountParseException(AmountParseErrorCode.invalid, input);
  }
  return value;
}

NumberFormat _numberFormat(String locale) => NumberFormat.decimalPatternDigits(
  locale: _safeLocale(locale),
  decimalDigits: 2,
);

String _decimalSeparator(String locale) =>
    _numberFormat(locale).symbols.DECIMAL_SEP;

String _groupSeparator(String locale) {
  final separator = _numberFormat(locale).symbols.GROUP_SEP;
  // В русской локали intl использует неразрывный пробел; в интерфейсе
  // приложения исторически используется обычный пробел.
  return separator == '\u00A0' ? ' ' : separator;
}

String _safeLocale(String locale) =>
    AppLocalizations.supportedLocales.any((item) => item.languageCode == locale)
    ? locale
    : 'en';

String _group(String digits, {required String locale}) {
  final separator = _groupSeparator(locale);
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write(separator);
    }
    buffer.write(digits[i]);
  }
  return buffer.toString();
}
