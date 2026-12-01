import 'package:flutter/foundation.dart';

/// Тип графика, который выбирает экран.
///
/// Набор не переключает тип автоматически: решение всегда принадлежит экрану.
enum ChartType { line, bar, donut, area }

/// Семантика серии.
///
/// `income` и `expense` означают доход и расход и не используются для
/// декоративного различения серий.
enum ChartSeriesTone { brand, income, expense }

/// Точка графика: локализованная подпись и сумма в минимальных единицах.
@immutable
class ChartPoint {
  const ChartPoint({
    required this.label,
    required this.minor,
    this.semanticLabel,
  });

  /// Подпись от экрана (дата, категория). Может быть пустой.
  final String label;

  /// Сумма в минимальных денежных единицах. Набор не переводит её в `double`.
  final BigInt minor;

  /// Необязательное уточнение для скринридера.
  final String? semanticLabel;

  bool get hasLabel => label.isNotEmpty;

  @override
  bool operator ==(Object other) =>
      other is ChartPoint &&
      other.label == label &&
      other.minor == minor &&
      other.semanticLabel == semanticLabel;

  @override
  int get hashCode => Object.hash(label, minor, semanticLabel);
}

/// Серия графика: точки одной валюты.
///
/// Валюта и число знаков после запятой задаются экраном; набор не угадывает
/// их по коду и не конвертирует суммы.
@immutable
class ChartSeries {
  const ChartSeries({
    required this.id,
    required this.label,
    required this.currencyCode,
    required this.decimalDigits,
    required this.points,
    this.tone = ChartSeriesTone.brand,
  });

  /// Стабильный идентификатор серии.
  final String id;

  /// Локализованное название от экрана.
  final String label;

  final String currencyCode;
  final int decimalDigits;
  final List<ChartPoint> points;
  final ChartSeriesTone tone;

  bool get isEmpty => points.isEmpty;

  @override
  bool operator ==(Object other) =>
      other is ChartSeries &&
      other.id == id &&
      other.label == label &&
      other.currencyCode == currencyCode &&
      other.decimalDigits == decimalDigits &&
      other.tone == tone &&
      listEquals(other.points, points);

  @override
  int get hashCode => Object.hash(
    id,
    label,
    currencyCode,
    decimalDigits,
    tone,
    Object.hashAll(points),
  );
}

/// Подготовленные экраном данные графика.
///
/// Сравнивается по содержимому, чтобы повторная передача тех же данных не
/// перезапускала анимацию и не сбрасывала выбранную точку.
@immutable
class ChartData {
  ChartData({required List<ChartSeries> series, this.periodLabel})
    : series = List<ChartSeries>.unmodifiable(series);

  final List<ChartSeries> series;

  /// Охват для семантики, например «Ноябрь 2026».
  final String? periodLabel;

  bool get isEmpty => series.isEmpty || series.any((item) => item.isEmpty);

  /// Число категорий (точек в первой серии).
  int get pointCount => series.isEmpty ? 0 : series.first.points.length;

  @override
  bool operator ==(Object other) =>
      other is ChartData &&
      other.periodLabel == periodLabel &&
      listEquals(other.series, series);

  @override
  int get hashCode => Object.hash(periodLabel, Object.hashAll(series));
}

/// Нарушение контракта входных данных.
///
/// Набор не исправляет такие данные молча: экран получает локализованное
/// сообщение об ошибке вместо искажённого графика.
enum ChartDataIssue {
  empty,
  donutNegativeValue,
  donutMultipleSeries,
  barSeriesLengthMismatch,
}

/// Проверяет входные данные под выбранный тип графика.
///
/// Возвращает `null`, если данные корректны. Пустой график считается
/// состоянием Empty, а не ошибкой.
ChartDataIssue? validateChartData(ChartType type, ChartData data) {
  if (data.isEmpty) return ChartDataIssue.empty;
  switch (type) {
    case ChartType.donut:
      if (data.series.length != 1) {
        return ChartDataIssue.donutMultipleSeries;
      }
      final points = data.series.first.points;
      if (points.any((point) => point.minor.isNegative)) {
        return ChartDataIssue.donutNegativeValue;
      }
      final total = points.fold(BigInt.zero, (sum, point) => sum + point.minor);
      if (total == BigInt.zero) return ChartDataIssue.empty;
    case ChartType.bar:
      final lengths = data.series.map((item) => item.points.length).toSet();
      if (lengths.length > 1) return ChartDataIssue.barSeriesLengthMismatch;
    case ChartType.line:
    case ChartType.area:
      break;
  }
  return null;
}
