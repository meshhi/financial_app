import 'package:finance_app/design_system/charts/chart_axis.dart';
import 'package:finance_app/design_system/charts/chart_models.dart';
import 'package:finance_app/shared/formatters/money_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

ChartSeries _series(List<int> values) => ChartSeries(
  id: 'series',
  label: 'Серия',
  currencyCode: 'RUB',
  decimalDigits: 2,
  points: [
    for (var index = 0; index < values.length; index++)
      ChartPoint(label: '$index', minor: BigInt.from(values[index])),
  ],
);

void main() {
  group('ChartValueScale', () {
    test('отношение монотонно и ограничено 0..1', () {
      final scale = ChartValueScale(min: BigInt.zero, max: BigInt.from(1000));
      expect(scale.ratioOf(BigInt.zero), 0);
      expect(scale.ratioOf(BigInt.from(1000)), 1);
      expect(
        scale.ratioOf(BigInt.from(400)),
        lessThan(scale.ratioOf(BigInt.from(600))),
      );
      for (final value in [
        BigInt.from(-100),
        BigInt.from(500),
        BigInt.from(2000),
      ]) {
        expect(scale.ratioOf(value), inInclusiveRange(0.0, 1.0));
      }
    });

    test('ненулевое значение даёт заметное отношение', () {
      final scale = ChartValueScale(
        min: BigInt.zero,
        max: BigInt.from(1000000),
      );
      expect(scale.ratioOf(BigInt.one), greaterThan(0));
      expect(scale.ratioOf(BigInt.one), lessThan(0.001));
    });

    test('вырожденный домен даёт 0.5', () {
      final scale = ChartValueScale(
        min: BigInt.from(500),
        max: BigInt.from(500),
      );
      expect(scale.isFlat, isTrue);
      expect(scale.ratioOf(BigInt.from(500)), 0.5);
      expect(scale.ratioOf(BigInt.from(999)), 0.5);
    });

    test('отрицательный домен отображается монотонно', () {
      final scale = ChartValueScale(
        min: BigInt.from(-1000),
        max: BigInt.from(1000),
      );
      expect(scale.ratioOf(BigInt.from(-1000)), 0);
      expect(scale.ratioOf(BigInt.from(1000)), 1);
      expect(scale.ratioOf(BigInt.zero), closeTo(0.5, 0.0001));
    });

    test('forSeries учитывает все серии и опционально включает ноль', () {
      final series = [
        _series([100, 400]),
        _series([50, 300]),
      ];
      final withoutZero = ChartValueScale.forSeries(series);
      expect(withoutZero.min, BigInt.from(50));
      expect(withoutZero.max, BigInt.from(400));

      final withZero = ChartValueScale.forSeries(series, includeZero: true);
      expect(withZero.min, BigInt.zero);
      expect(withZero.max, BigInt.from(400));
    });

    test('forSeries добавляет ноль к отрицательному домену', () {
      final scale = ChartValueScale.forSeries([
        _series([-500, -100]),
      ], includeZero: true);
      expect(scale.min, BigInt.from(-500));
      expect(scale.max, BigInt.zero);
    });
  });

  test('точность 9007199254740993 не теряется при выводе суммы', () {
    final text = formatMinor(
      BigInt.parse('9007199254740993'),
      'RUB',
      2,
      locale: 'ru',
    );
    final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
    expect(digits, '9007199254740993');
    expect(text, contains('RUB'));
  });
}
