import 'package:finance_app/design_system/charts/chart_axis.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late AppLocalizations ru;
  late AppLocalizations en;

  setUpAll(() async {
    ru = await AppLocalizations.delegate.load(const Locale('ru'));
    en = await AppLocalizations.delegate.load(const Locale('en'));
  });

  group('ChartAxisLabelFormatter', () {
    test('104 900 копеек сокращаются до «1,0 тыс.»', () {
      expect(
        ChartAxisLabelFormatter.format(BigInt.from(104900), 2, ru),
        '1,0 тыс.',
      );
    });

    test('999 999 повышает уровень до «1,0 млн», а не «1000,0 тыс.»', () {
      expect(
        ChartAxisLabelFormatter.format(BigInt.from(999999), 0, ru),
        '1,0 млн',
      );
    });

    test('значения меньше 1 000 выводятся без суффикса', () {
      expect(
        ChartAxisLabelFormatter.format(BigInt.from(12345), 2, ru),
        '123,5',
      );
      expect(ChartAxisLabelFormatter.format(BigInt.from(999), 0, ru), '999');
    });

    test('JPY без дробной части не получает десятичный разделитель', () {
      expect(
        ChartAxisLabelFormatter.format(BigInt.from(12345), 0, ru),
        '12,3 тыс.',
      );
      expect(ChartAxisLabelFormatter.format(BigInt.from(999), 0, ru), '999');
    });

    test('три знака после запятой не обрезаются и не бросают', () {
      expect(
        ChartAxisLabelFormatter.format(BigInt.from(1234567), 3, ru),
        '1,2 тыс.',
      );
    });

    test('10^18 не бросает и не даёт бесконечную строку', () {
      final text = ChartAxisLabelFormatter.format(
        BigInt.from(10).pow(18),
        2,
        ru,
      );
      expect(text, endsWith('млрд'));
      expect(text.contains('e'), isFalse);
      expect(text.length, lessThan(40));
    });

    test('отрицательное значение получает префикс минус', () {
      expect(
        ChartAxisLabelFormatter.format(BigInt.from(-12345), 2, ru),
        '-123,5',
      );
    });

    test('английская локаль использует точку и суффикс без пробела', () {
      expect(
        ChartAxisLabelFormatter.format(BigInt.from(104900), 2, en),
        '1.0K',
      );
    });
  });

  group('ChartAxisTicks', () {
    test('тики покрывают домен и строго возрастают', () {
      final ticks = ChartAxisTicks.compute(
        BigInt.zero,
        BigInt.from(123456),
        maxTicks: 5,
        decimalDigits: 2,
      );
      expect(ticks.ticks.length, inInclusiveRange(2, 6));
      expect(ticks.min, lessThanOrEqualTo(BigInt.zero));
      expect(ticks.max, greaterThanOrEqualTo(BigInt.from(123456)));
      expect(ticks.step, greaterThan(BigInt.zero));
      for (var index = 1; index < ticks.ticks.length; index++) {
        expect(ticks.ticks[index], greaterThan(ticks.ticks[index - 1]));
      }
    });

    test('нулевой домен получает единичный шаг, а не пустой список', () {
      final ticks = ChartAxisTicks.compute(
        BigInt.zero,
        BigInt.zero,
        maxTicks: 5,
        decimalDigits: 2,
      );
      expect(ticks.ticks, [BigInt.zero, BigInt.from(100)]);
      expect(ticks.divisions, 1);
    });

    test('отрицательный домен содержит ноль и покрывает границы', () {
      final ticks = ChartAxisTicks.compute(
        BigInt.from(-500),
        BigInt.from(500),
        maxTicks: 5,
        decimalDigits: 2,
      );
      expect(ticks.min, lessThanOrEqualTo(BigInt.from(-500)));
      expect(ticks.max, greaterThanOrEqualTo(BigInt.from(500)));
      expect(ticks.ticks.contains(BigInt.zero), isTrue);
    });
  });

  group('ChartAxisLabels', () {
    test(
      '31 подпись прореживается до ≤ 4 с сохранением первой и последней',
      () {
        final labels = List<String>.generate(31, (index) => '${index + 1}');
        final indices = ChartAxisLabels.selectIndices(labels, 4);
        expect(indices.length, lessThanOrEqualTo(4));
        expect(indices.first, 0);
        expect(indices.last, 30);
        for (var index = 1; index < indices.length; index++) {
          expect(indices[index], greaterThan(indices[index - 1]));
        }
      },
    );

    test('короткий список выводится полностью', () {
      expect(ChartAxisLabels.selectIndices(const ['A', 'B', 'C'], 4), [
        0,
        1,
        2,
      ]);
    });

    test('maxLabelsFor учитывает ширину подписи и промежуток', () {
      expect(
        ChartAxisLabels.maxLabelsFor(
          plotWidth: 300,
          maxLabelWidth: 40,
          count: 31,
        ),
        6,
      );
    });
  });
}
