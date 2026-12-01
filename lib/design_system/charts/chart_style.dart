import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import 'chart_models.dart';

/// Палитра серий и категорий.
///
/// Порядок фиксирован и не зависит от данных. `income`/`expense` применяются
/// только по явной семантике дохода или расхода и не участвуют в круговом
/// порядке.
abstract final class ChartPalette {
  /// Цвет элемента по его индексу.
  ///
  /// Для Line/Area/Bar индекс — индекс серии, для Donut — индекс категории.
  static Color resolve(
    BuildContext context, {
    required int index,
    ChartSeriesTone tone = ChartSeriesTone.brand,
  }) {
    final colors = context.appColors;
    if (tone == ChartSeriesTone.income) return colors.income;
    if (tone == ChartSeriesTone.expense) return colors.expense;
    return switch (index % 4) {
      0 => colors.primary,
      1 => colors.orange,
      2 => colors.blue,
      _ => colors.primaryDeep,
    };
  }

  /// Цвет для состояния Disabled: приглушается только серия, подписи остаются
  /// читаемыми, поэтому общий `Opacity` не используется.
  static Color resolveDisabled(
    BuildContext context, {
    required int index,
    ChartSeriesTone tone = ChartSeriesTone.brand,
  }) => resolve(
    context,
    index: index,
    tone: tone,
  ).withValues(alpha: ChartStyle.disabledAlpha);
}

/// Короткая анимация появления и смены данных.
abstract final class ChartMotion {
  static const Duration duration = Duration(milliseconds: 200);
  static const Curve curve = Curves.easeOut;

  /// Чистая функция для unit-тестов.
  static Duration durationFor({required bool disableAnimations}) =>
      disableAnimations ? Duration.zero : duration;

  /// Длительность из системной настройки reduced motion.
  static Duration durationOf(BuildContext context) =>
      durationFor(disableAnimations: MediaQuery.disableAnimationsOf(context));
}

/// Внутренняя геометрия графика.
abstract final class ChartStyle {
  static const double spotRadius = 2.5;
  static const double lineWidth = 2.0;

  /// Радиус зоны нажатия: 20 dp вокруг центра точки или столбца.
  static const double touchSlop = AppSpacing.xl;

  static const double groupsSpace = AppSpacing.sm;
  static const double barsSpace = AppSpacing.xxs;
  static const double minBarHeight = AppSpacing.xxs;

  static const double gridStrokeWidth = 0.5;
  static const double zeroLineStrokeWidth = 1.0;
  static const double axisGap = AppSpacing.sm;

  static const double minValueAxisWidth = 32.0;
  static const double maxValueAxisWidth = 72.0;
  static const double minCategoryAxisHeight = 18.0;
  static const double maxCategoryAxisHeight = 32.0;

  static const double tooltipMaxWidth = 220.0;
  static const double tooltipGap = AppSpacing.sm;
  static const double tooltipEdge = AppSpacing.xs;

  static const double legendDotSize = AppSpacing.sm;
  static const double legendItemGap = AppSpacing.md;
  static const double legendRowGap = AppSpacing.xs;

  static const double disabledAlpha = 0.45;
  static const double areaAlphaLight = 0.18;
  static const double areaAlphaDark = 0.24;

  /// Доля ширины слота, которую занимает группа столбцов.
  static const double barSlotFill = 0.7;
  static const double minBarWidth = 0.5;

  static const double donutRingWidth = 26.0;
  static const double donutSelectedRingWidth = 32.0;
  static const double donutCenterRadiusFactor = 0.62;
  static const double donutSectionGap = AppSpacing.xxs;

  static double areaAlpha(BuildContext context) =>
      context.appColors.isDark ? areaAlphaDark : areaAlphaLight;
}

/// Область построения графика в координатах виджета.
///
/// Левый отступ равен `reservedSize` оси значений, нижний — оси категорий;
/// те же значения передаются в `titlesData`, поэтому отображение
/// «индекс ↔ пиксель» совпадает с нарисованными точками.
@immutable
class ChartGeometry {
  const ChartGeometry({
    required this.plotLeft,
    required this.plotTop,
    required this.plotRight,
    required this.plotBottom,
  });

  factory ChartGeometry.resolve({
    required Size size,
    required double leftReserved,
    required double bottomReserved,
    double topPadding = ChartStyle.spotRadius + 2,
    double rightPadding = ChartStyle.spotRadius + 2,
  }) {
    return ChartGeometry(
      plotLeft: leftReserved,
      plotTop: topPadding,
      plotRight: math.max(leftReserved, size.width - rightPadding),
      plotBottom: math.max(topPadding, size.height - bottomReserved),
    );
  }

  final double plotLeft;
  final double plotTop;
  final double plotRight;
  final double plotBottom;

  double get plotWidth => math.max(0, plotRight - plotLeft);
  double get plotHeight => math.max(0, plotBottom - plotTop);

  /// X точки Line/Area по её индексу.
  double xForIndex(int index, int count) {
    if (count <= 0) return plotLeft;
    if (count == 1) return plotLeft + plotWidth / 2;
    return plotLeft + (plotWidth * index) / (count - 1);
  }

  /// Ближайший индекс точки Line/Area.
  int indexAt(double dx, int count) {
    if (count <= 1) return 0;
    final step = plotWidth / (count - 1);
    if (step <= 0) return 0;
    return ((dx - plotLeft) / step).round().clamp(0, count - 1);
  }

  /// Y геометрического отношения `0..1` (0 — низ области).
  double yForRatio(double ratio) =>
      plotBottom - ratio.clamp(0.0, 1.0) * plotHeight;

  /// Центр слота категории Bar.
  double xForSlot(int index, int count) {
    if (count <= 0) return plotLeft;
    return plotLeft + (index + 0.5) * (plotWidth / count);
  }

  /// Слот категории Bar под координатой.
  int slotAt(double dx, int count) {
    if (count <= 0) return 0;
    final slot = plotWidth / count;
    if (slot <= 0) return 0;
    return ((dx - plotLeft) / slot).floor().clamp(0, count - 1);
  }

  /// Центр группы столбцов с учётом реальной ширины группы.
  double barCenter(int index, ChartBarLayout layout) =>
      plotLeft + layout.groupWidth / 2 + index * layout.slotWidth;
}

/// Раскладка группированных столбцов.
///
/// Ширина группы и промежутки подбираются так, чтобы столбцы одной категории
/// не пересекались даже на 320 dp при 31 категории и 3 сериях.
@immutable
class ChartBarLayout {
  const ChartBarLayout({
    required this.slotWidth,
    required this.groupWidth,
    required this.barWidth,
    required this.barsSpace,
    required this.groupsSpace,
  });

  factory ChartBarLayout.compute({
    required double plotWidth,
    required int categories,
    required int series,
  }) {
    if (categories <= 0 || series <= 0 || plotWidth <= 0) {
      return const ChartBarLayout(
        slotWidth: 0,
        groupWidth: 0,
        barWidth: 0,
        barsSpace: 0,
        groupsSpace: 0,
      );
    }
    final slot = plotWidth / categories;
    final group = slot * ChartStyle.barSlotFill;
    final gaps = series - 1;
    var space = gaps <= 0
        ? 0.0
        : math.min(ChartStyle.barsSpace, group * 0.12 / gaps);
    var width = (group - gaps * space) / series;
    if (width < ChartStyle.minBarWidth) {
      width = ChartStyle.minBarWidth;
      space = gaps <= 0 ? 0 : math.max(0, (group - series * width) / gaps);
    }
    final groupWidth = series * width + gaps * space;
    return ChartBarLayout(
      slotWidth: slot,
      groupWidth: groupWidth,
      barWidth: width,
      barsSpace: space,
      groupsSpace: math.max(0, slot - groupWidth),
    );
  }

  final double slotWidth;
  final double groupWidth;
  final double barWidth;
  final double barsSpace;
  final double groupsSpace;

  bool get isValid => slotWidth > 0 && groupWidth > 0 && barWidth > 0;

  /// Границы столбцов одной категории в координатах области построения.
  List<({double left, double right})> barSpans(int category, int series) {
    final start = slotWidth * category + slotWidth / 2 - groupWidth / 2;
    return [
      for (var index = 0; index < series; index++)
        (
          left: start + index * (barWidth + barsSpace),
          right: start + index * (barWidth + barsSpace) + barWidth,
        ),
    ];
  }
}

/// Геометрия кольца Donut и hit-test по секторам.
@immutable
class ChartDonutGeometry {
  const ChartDonutGeometry({
    required this.center,
    required this.innerRadius,
    required this.outerRadius,
  });

  factory ChartDonutGeometry.resolve(Size size) {
    final available =
        math.min(size.width, size.height) / 2 -
        ChartStyle.spotRadius -
        (ChartStyle.donutSelectedRingWidth - ChartStyle.donutRingWidth);
    final outer = math.max(0.0, available);
    final inner = math.max(0.0, outer - ChartStyle.donutRingWidth);
    return ChartDonutGeometry(
      center: Offset(size.width / 2, size.height / 2),
      innerRadius: inner,
      outerRadius:
          outer +
          (ChartStyle.donutSelectedRingWidth - ChartStyle.donutRingWidth),
    );
  }

  final Offset center;
  final double innerRadius;
  final double outerRadius;

  /// Индекс сектора под точкой или `null`, если нажатие вне кольца.
  int? hitTest(Offset position, List<BigInt> shares) {
    final delta = position - center;
    final distance = delta.distance;
    if (distance < innerRadius || distance > outerRadius) return null;
    final total = shares.fold(BigInt.zero, (sum, share) => sum + share);
    if (total <= BigInt.zero) return null;
    var angle = math.atan2(delta.dy, delta.dx) * 180 / math.pi;
    angle = (angle + 90 + 360) % 360;
    var cumulative = 0.0;
    for (var index = 0; index < shares.length; index++) {
      final sweep = shares[index] * BigInt.from(3600000) ~/ total;
      final end = cumulative + sweep.toDouble() / 10000;
      if (angle >= cumulative && angle < end) return index;
      cumulative = end;
    }
    return shares.length - 1;
  }

  /// Точка для позиционирования tooltip у середины сектора.
  Offset sectionAnchor(int index, List<BigInt> shares) {
    final total = shares.fold(BigInt.zero, (sum, share) => sum + share);
    if (total <= BigInt.zero || shares.isEmpty) return center;
    final safeIndex = index.clamp(0, shares.length - 1);
    var before = BigInt.zero;
    for (var i = 0; i < safeIndex; i++) {
      before += shares[i];
    }
    final mid =
        (before + shares[safeIndex] ~/ BigInt.two) *
        BigInt.from(3600000) ~/
        total;
    final degrees = -90 + mid.toDouble() / 10000;
    final radians = degrees * math.pi / 180;
    final radius = (innerRadius + outerRadius) / 2;
    return center +
        Offset(math.cos(radians) * radius, math.sin(radians) * radius);
  }
}
