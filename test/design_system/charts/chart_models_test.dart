import 'package:finance_app/design_system/charts/chart_models.dart';
import 'package:flutter_test/flutter_test.dart';

ChartSeries _series({
  String id = 'series',
  List<int> values = const [100, 200],
  String currency = 'RUB',
  ChartSeriesTone tone = ChartSeriesTone.brand,
}) => ChartSeries(
  id: id,
  label: 'Серия $id',
  currencyCode: currency,
  decimalDigits: 2,
  tone: tone,
  points: [
    for (var index = 0; index < values.length; index++)
      ChartPoint(label: '$index', minor: BigInt.from(values[index])),
  ],
);

void main() {
  group('validateChartData', () {
    test('пустой список серий — Empty', () {
      final data = ChartData(series: const []);
      expect(data.isEmpty, isTrue);
      expect(validateChartData(ChartType.line, data), ChartDataIssue.empty);
    });

    test('серия без точек — Empty', () {
      final data = ChartData(series: [_series(values: const [])]);
      expect(validateChartData(ChartType.bar, data), ChartDataIssue.empty);
    });

    test('отрицательное значение в Donut — нарушение контракта', () {
      final data = ChartData(
        series: [
          _series(values: const [100, -50]),
        ],
      );
      expect(
        validateChartData(ChartType.donut, data),
        ChartDataIssue.donutNegativeValue,
      );
    });

    test('две серии в Donut — нарушение контракта', () {
      final data = ChartData(
        series: [
          _series(id: 'a'),
          _series(id: 'b'),
        ],
      );
      expect(
        validateChartData(ChartType.donut, data),
        ChartDataIssue.donutMultipleSeries,
      );
    });

    test('нулевой Donut считается пустым, а не ошибкой', () {
      final data = ChartData(
        series: [
          _series(values: const [0, 0]),
        ],
      );
      expect(validateChartData(ChartType.donut, data), ChartDataIssue.empty);
    });

    test('разная длина серий Bar — нарушение контракта', () {
      final data = ChartData(
        series: [
          _series(id: 'a', values: const [1, 2, 3]),
          _series(id: 'b', values: const [1, 2]),
        ],
      );
      expect(
        validateChartData(ChartType.bar, data),
        ChartDataIssue.barSeriesLengthMismatch,
      );
    });

    test('корректные данные возвращают null', () {
      final data = ChartData(
        series: [
          _series(id: 'a', values: const [1, 2, 3]),
          _series(id: 'b', values: const [4, 5, 6]),
        ],
      );
      expect(validateChartData(ChartType.bar, data), isNull);
      expect(
        validateChartData(ChartType.line, ChartData(series: [_series()])),
        isNull,
      );
    });
  });

  group('равенство по содержимому', () {
    test('ChartPoint сравнивается по полям', () {
      expect(
        ChartPoint(label: 'A', minor: BigInt.from(10)),
        ChartPoint(label: 'A', minor: BigInt.from(10)),
      );
      expect(
        ChartPoint(label: 'A', minor: BigInt.from(10)).hashCode,
        ChartPoint(label: 'A', minor: BigInt.from(10)).hashCode,
      );
      expect(
        ChartPoint(label: 'A', minor: BigInt.from(10)),
        isNot(ChartPoint(label: 'B', minor: BigInt.from(10))),
      );
    });

    test('ChartSeries сравнивается по точкам и валюте', () {
      expect(_series(), _series());
      expect(_series().hashCode, _series().hashCode);
      expect(_series(), isNot(_series(currency: 'USD')));
      expect(_series(), isNot(_series(tone: ChartSeriesTone.income)));
    });

    test('ChartData сравнивается по содержимому и периоду', () {
      final first = ChartData(series: [_series()], periodLabel: '2026');
      final second = ChartData(series: [_series()], periodLabel: '2026');
      expect(first, second);
      expect(first.hashCode, second.hashCode);
      expect(first, isNot(ChartData(series: [_series()], periodLabel: '2025')));
    });

    test('series защищён от внешнего изменения', () {
      final data = ChartData(series: [_series()]);
      expect(
        () => data.series.add(_series(id: 'other')),
        throwsUnsupportedError,
      );
    });
  });
}
