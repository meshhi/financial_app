import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../l10n/app_localizations.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';
import 'chart_models.dart';
import 'chart_style.dart';

/// Проекция `BigInt` в геометрическое отношение 0..1.
///
/// В `double` переводится только отношение, а не сумма: шаги считаются в
/// `BigInt`, поэтому порядок величин и точность не теряются.
class ChartValueScale {
  const ChartValueScale({required this.min, required this.max});

  /// Строит шкалу по всем точкам серий.
  ///
  /// Для Bar и Area домен включает ноль: у столбцов и заливки есть база.
  factory ChartValueScale.forSeries(
    Iterable<ChartSeries> series, {
    bool includeZero = false,
  }) {
    BigInt? minimum;
    BigInt? maximum;
    for (final item in series) {
      for (final point in item.points) {
        minimum = minimum == null || point.minor < minimum
            ? point.minor
            : minimum;
        maximum = maximum == null || point.minor > maximum
            ? point.minor
            : maximum;
      }
    }
    var lower = minimum ?? BigInt.zero;
    var upper = maximum ?? BigInt.zero;
    if (includeZero) {
      if (lower > BigInt.zero) lower = BigInt.zero;
      if (upper < BigInt.zero) upper = BigInt.zero;
    }
    return ChartValueScale(min: lower, max: upper);
  }

  static const _steps = 1 << 20;

  final BigInt min;
  final BigInt max;

  bool get isFlat => min == max;

  /// Число фиксированных шагов от [min] до [max] в диапазоне `0..2^20`.
  int stepsOf(BigInt value) {
    if (isFlat) return _steps ~/ 2;
    final raw = ((value - min) * BigInt.from(_steps)) ~/ (max - min);
    if (raw.isNegative) return 0;
    if (raw > BigInt.from(_steps)) return _steps;
    return raw.toInt();
  }

  /// Геометрическое отношение точки; при вырожденном домене — `0.5`.
  double ratioOf(BigInt value) => stepsOf(value) / _steps;
}

/// Набор «красивых» тиков оси значений, вычисленный в `BigInt`.
class ChartAxisTicks {
  const ChartAxisTicks({required this.ticks, required this.step});

  final List<BigInt> ticks;
  final BigInt step;

  BigInt get min => ticks.first;
  BigInt get max => ticks.last;

  /// Число интервалов между крайними тиками.
  int get divisions => math.max(1, ticks.length - 1);

  /// Шаг выбирается из ряда `1, 2, 5 × 10^k` минимальным, который не меньше
  /// `ceil(span / (maxTicks - 1))`. Тики покрывают домен: от нижней границы
  /// вниз до кратного шага и до верхней границы вверх.
  static ChartAxisTicks compute(
    BigInt min,
    BigInt max, {
    int maxTicks = 5,
    int decimalDigits = 2,
  }) {
    final lower = min <= max ? min : max;
    final upper = min <= max ? max : min;
    final limit = maxTicks < 2 ? 2 : maxTicks;
    final unit = BigInt.from(10).pow(decimalDigits < 0 ? 0 : decimalDigits);

    if (lower == upper) {
      if (lower == BigInt.zero) {
        return ChartAxisTicks(ticks: [BigInt.zero, unit], step: unit);
      }
      return ChartAxisTicks(ticks: [lower - unit, lower + unit], step: unit);
    }

    final span = upper - lower;
    final rawStep = _ceilDiv(span, BigInt.from(limit - 1));
    var step = _niceStep(rawStep);
    if (unit > BigInt.one && step > unit && step % unit != BigInt.zero) {
      step = _ceilDiv(step, unit) * unit;
    }
    final first = _floorDiv(lower, step) * step;
    final last = _ceilDiv(upper, step) * step;
    final ticks = <BigInt>[];
    for (var value = first; value <= last; value += step) {
      ticks.add(value);
      if (ticks.length > 64) break;
    }
    return ChartAxisTicks(ticks: ticks, step: step);
  }

  static BigInt _niceStep(BigInt raw) {
    if (raw <= BigInt.one) return BigInt.one;
    var magnitude = BigInt.one;
    while (magnitude * BigInt.from(10) <= raw) {
      magnitude *= BigInt.from(10);
    }
    for (final multiplier in const [1, 2, 5, 10]) {
      final candidate = magnitude * BigInt.from(multiplier);
      if (candidate >= raw) return candidate;
    }
    return magnitude * BigInt.from(10);
  }

  static BigInt _ceilDiv(BigInt value, BigInt divisor) =>
      (value + divisor - BigInt.one) ~/ divisor;

  static BigInt _floorDiv(BigInt value, BigInt divisor) {
    final quotient = value ~/ divisor;
    final remainder = value - quotient * divisor;
    return remainder.isNegative ? quotient - BigInt.one : quotient;
  }
}

/// Сокращённая подпись оси значений.
///
/// Один знак после запятой начиная с 1 000, локализованные суффиксы и
/// повышение уровня на границе (`999 999` → «1,0 млн», а не «1000,0 тыс.»).
/// Код валюты на ось не выводится.
abstract final class ChartAxisLabelFormatter {
  static const _thousandTenths = 1000;
  static const _millionTenths = 1000000;
  static const _billionTenths = 1000000000;
  static const _suffixThreshold = 10000;

  static String format(BigInt minor, int decimalDigits, AppLocalizations l10n) {
    final digits = decimalDigits < 0 ? 0 : decimalDigits;
    final unit = BigInt.from(10).pow(digits);
    final negative = minor.isNegative;
    final tenths = _roundDiv(minor.abs() * BigInt.from(10), unit);
    final separator = NumberFormat.decimalPattern(l10n.localeName)
        .symbols
        .DECIMAL_SEP;

    final text = _abbreviate(tenths, separator, l10n);
    return negative ? '-$text' : text;
  }

  static String _abbreviate(
    BigInt tenths,
    String separator,
    AppLocalizations l10n,
  ) {
    if (tenths < BigInt.from(_suffixThreshold)) {
      return _decimal(tenths, separator);
    }
    var divisor = BigInt.from(_thousandTenths);
    var suffix = l10n.chartAxisSuffixThousand;
    var scaled = _roundDiv(tenths, divisor);
    if (scaled >= BigInt.from(_suffixThreshold)) {
      divisor = BigInt.from(_millionTenths);
      suffix = l10n.chartAxisSuffixMillion;
      scaled = _roundDiv(tenths, divisor);
    }
    if (scaled >= BigInt.from(_suffixThreshold)) {
      divisor = BigInt.from(_billionTenths);
      suffix = l10n.chartAxisSuffixBillion;
      scaled = _roundDiv(tenths, divisor);
    }
    return l10n.chartAxisAbbreviated(_decimalFixed(scaled, separator), suffix);
  }

  /// `tenths` — десятые доли денежной единицы.
  static String _decimal(BigInt tenths, String separator) {
    final integer = tenths ~/ BigInt.from(10);
    final fraction = tenths % BigInt.from(10);
    if (fraction == BigInt.zero) return integer.toString();
    return '${integer.toString()}$separator${fraction.toString()}';
  }

  /// Сокращённая подпись всегда содержит один знак после разделителя.
  static String _decimalFixed(BigInt tenths, String separator) {
    final integer = tenths ~/ BigInt.from(10);
    final fraction = tenths % BigInt.from(10);
    return '${integer.toString()}$separator${fraction.toString()}';
  }

  static BigInt _roundDiv(BigInt value, BigInt divisor) =>
      (value + divisor ~/ BigInt.two) ~/ divisor;
}

/// Прореживание подписей категорий и измерение их ширины.
abstract final class ChartAxisLabels {
  /// Индексы подписей для вывода: первый и последний включаются всегда,
  /// промежуточные — по шагу. Пара ближе шага отбрасывается.
  static List<int> selectIndices(List<String> labels, int maxLabels) {
    final count = labels.length;
    if (count == 0) return const [];
    final limit = maxLabels.clamp(2, count);
    if (count <= limit) {
      return List<int>.generate(count, (index) => index);
    }
    final step = ((count - 1) / (limit - 1)).ceil();
    final result = <int>[0];
    for (var index = step; index < count - 1; index += step) {
      if (count - 1 - index >= step) result.add(index);
    }
    result.add(count - 1);
    return result;
  }

  /// Сколько подписей помещается в область построения.
  static int maxLabelsFor({
    required double plotWidth,
    required double maxLabelWidth,
    required int count,
    double gap = AppSpacing.sm,
  }) {
    if (count <= 0) return 0;
    if (maxLabelWidth <= 0) return count;
    final fit = (plotWidth / (maxLabelWidth + gap)).floor();
    return fit.clamp(2, count);
  }

  static double measureWidth(String text, TextStyle style, TextScaler scaler) {
    if (text.isEmpty) return 0;
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    return painter.width;
  }

  static double measureHeight(String text, TextStyle style, TextScaler scaler) {
    final painter = TextPainter(
      text: TextSpan(text: text.isEmpty ? '0' : text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    return painter.height;
  }

  /// Ширина подписи оси значений по типографической шкале.
  static TextStyle axisStyle(Color color) =>
      AppTypography.caption.copyWith(color: color);
}

/// Готовое описание осей и геометрии для тел Line и Bar.
///
/// Собирается один раз в `AppChart`, чтобы подписи, тики и hit-test
/// использовали одни и те же числа.
@immutable
class ChartAxisSpec {
  const ChartAxisSpec({
    required this.scale,
    required this.ticks,
    required this.tickLabels,
    required this.leftReserved,
    required this.bottomReserved,
    required this.geometry,
    required this.categoryLabels,
    required this.visibleCategories,
    required this.slotWidth,
    required this.barLayout,
    required this.decimalDigits,
  });

  /// Шкала, построенная по границам тиков: по ней считаются все `y`.
  final ChartValueScale scale;

  final ChartAxisTicks ticks;
  final List<String> tickLabels;
  final double leftReserved;
  final double bottomReserved;
  final ChartGeometry geometry;
  final List<String> categoryLabels;
  final Set<int> visibleCategories;
  final double slotWidth;
  final ChartBarLayout barLayout;
  final int decimalDigits;
}
