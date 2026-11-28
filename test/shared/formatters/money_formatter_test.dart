import 'package:finance_app/core/domain/money.dart';
import 'package:finance_app/shared/formatters/money_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatMoney', () {
    test('использует русские разделители и сохраняет BigInt', () {
      final money = Money(BigInt.from(123456), 'RUB');
      expect(formatMoney(money, 2, locale: 'ru'), '1 234,56 RUB');
    });

    test('использует английские разделители', () {
      final money = Money(BigInt.from(123456), 'RUB');
      expect(formatMoney(money, 2, locale: 'en'), '1,234.56 RUB');
    });

    test('отрицательная сумма и нулевая точность', () {
      expect(
        formatMoney(Money(BigInt.from(-15000), 'RUB'), 2, locale: 'en'),
        '-150.00 RUB',
      );
      expect(
        formatMoney(Money(BigInt.from(1234), 'JPY'), 0, locale: 'ru'),
        '1 234 JPY',
      );
    });

    test('не теряет точность больше 2^53', () {
      final minor = BigInt.parse('9007199254740993123');
      final formatted = formatMoney(Money(minor, 'RUB'), 2, locale: 'en');
      expect(formatted, '90,071,992,547,409,931.23 RUB');
      expect(parseAmount('90,071,992,547,409,931.23', 2, locale: 'en'), minor);
    });
  });

  group('parseAmount', () {
    test('понимает группировку и десятичный разделитель локали', () {
      expect(parseAmount('1 234,56', 2, locale: 'ru'), BigInt.from(123456));
      expect(
        parseAmount('1\u00A0234,56', 2, locale: 'ru'),
        BigInt.from(123456),
      );
      expect(parseAmount('1,234.56', 2, locale: 'en'), BigInt.from(123456));
    });

    test('дополняет дробную часть до точности валюты', () {
      expect(parseAmount('10', 2, locale: 'ru'), BigInt.from(1000));
    });

    test('возвращает локализованный код ошибки', () {
      expect(
        () => parseAmount('', 2, locale: 'ru'),
        throwsA(
          isA<AmountParseException>().having(
            (error) => error.code,
            'code',
            AmountParseErrorCode.empty,
          ),
        ),
      );
      expect(
        () => parseAmount('1,234', 2, locale: 'ru'),
        throwsA(
          isA<AmountParseException>().having(
            (error) => error.code,
            'code',
            AmountParseErrorCode.tooManyDecimals,
          ),
        ),
      );
      expect(
        () => parseAmount('abc', 2, locale: 'en'),
        throwsA(
          isA<AmountParseException>().having(
            (error) => error.code,
            'code',
            AmountParseErrorCode.invalid,
          ),
        ),
      );
    });
  });
}
