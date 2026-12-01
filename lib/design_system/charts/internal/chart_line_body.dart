import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/widgets.dart';

import '../../tokens/app_colors.dart';
import '../../tokens/app_typography.dart';
import '../chart_axis.dart';
import '../chart_models.dart';
import '../chart_style.dart';

/// Строит общие оси для Line, Area и Bar.
///
/// Bar импортирует этот файл, чтобы не дублировать форматирование тиков,
/// прореживание категорий и `reservedSize`.
FlTitlesData buildChartTitles(BuildContext context, ChartAxisSpec spec) {
  final colors = context.appColors;
  final scaler = MediaQuery.textScalerOf(context);
  final axisStyle = ChartAxisLabels.axisStyle(colors.textSecondary);
  final labelStyle = AppTypography.caption.copyWith(
    color: colors.textSecondary,
  );
  final divisions = spec.ticks.divisions;
  final interval = 1 / divisions;

  return FlTitlesData(
    show: true,
    topTitles: const AxisTitles(
      sideTitles: SideTitles(showTitles: false, reservedSize: 0),
    ),
    rightTitles: const AxisTitles(
      sideTitles: SideTitles(showTitles: false, reservedSize: 0),
    ),
    leftTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: spec.leftReserved,
        interval: interval,
        minIncluded: true,
        maxIncluded: true,
        getTitlesWidget: (value, meta) {
          final index = (value / interval).round();
          if (index < 0 || index >= spec.tickLabels.length) {
            return const SizedBox.shrink();
          }
          if ((value - index * interval).abs() > interval * 0.01) {
            return const SizedBox.shrink();
          }
          final text = spec.tickLabels[index];
          final width = ChartAxisLabels.measureWidth(text, axisStyle, scaler);
          if (width > spec.leftReserved) return const SizedBox.shrink();
          return SideTitleWidget(
            meta: meta,
            space: ChartStyle.axisGap,
            child: Text(text, style: axisStyle, maxLines: 1),
          );
        },
      ),
    ),
    bottomTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: spec.bottomReserved,
        interval: 1,
        minIncluded: true,
        maxIncluded: true,
        getTitlesWidget: (value, meta) {
          final target = value.roundToDouble();
          if ((value - target).abs() > 0.01) {
            return const SizedBox.shrink();
          }
          final index = target.toInt();
          if (index < 0 || index >= spec.categoryLabels.length) {
            return const SizedBox.shrink();
          }
          if (!spec.visibleCategories.contains(index)) {
            return const SizedBox.shrink();
          }
          final label = spec.categoryLabels[index];
          if (label.isEmpty) return const SizedBox.shrink();
          return SideTitleWidget(
            meta: meta,
            space: ChartStyle.axisGap,
            fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
            child: SizedBox(
              width: spec.slotWidth,
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: labelStyle,
              ),
            ),
          );
        },
      ),
    ),
  );
}

/// Тело Line и Area поверх FL Chart.
///
/// Набор не включает встроенные касания библиотеки: tooltip и подсветку
/// выбора рисует `AppChart`, поэтому `lineTouchData` выключен.
class ChartLineBody extends StatelessWidget {
  const ChartLineBody({
    super.key,
    required this.data,
    required this.spec,
    required this.isArea,
    required this.disabled,
  });

  final ChartData data;
  final ChartAxisSpec spec;
  final bool isArea;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final count = data.pointCount;
    final minX = count > 1 ? 0.0 : -1.0;
    final maxX = count > 1 ? (count - 1).toDouble() : 1.0;
    return LineChart(
      LineChartData(
        minX: minX,
        maxX: maxX,
        minY: 0,
        maxY: 1,
        lineTouchData: const LineTouchData(enabled: false),
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 1 / spec.ticks.divisions,
          getDrawingHorizontalLine: (value) => FlLine(
            color: context.appColors.divider,
            strokeWidth: ChartStyle.gridStrokeWidth,
          ),
        ),
        titlesData: buildChartTitles(context, spec),
        extraLinesData: _zeroLine(context),
        lineBarsData: [
          for (var index = 0; index < data.series.length; index++)
            _lineData(context, data.series[index], index, count),
        ],
      ),
      duration: ChartMotion.durationOf(context),
      curve: ChartMotion.curve,
    );
  }

  LineChartBarData _lineData(
    BuildContext context,
    ChartSeries series,
    int index,
    int count,
  ) {
    final color = disabled
        ? ChartPalette.resolveDisabled(context, index: index, tone: series.tone)
        : ChartPalette.resolve(context, index: index, tone: series.tone);
    final spots = <FlSpot>[
      for (var pointIndex = 0; pointIndex < series.points.length; pointIndex++)
        FlSpot(
          count > 1 ? pointIndex.toDouble() : 0,
          spec.scale.ratioOf(series.points[pointIndex].minor),
        ),
    ];
    return LineChartBarData(
      spots: spots,
      color: color,
      barWidth: ChartStyle.lineWidth,
      isCurved: false,
      isStrokeCapRound: true,
      dotData: FlDotData(
        show: true,
        getDotPainter: (spot, percent, bar, pointIndex) => FlDotCirclePainter(
          radius: ChartStyle.spotRadius,
          color: color,
          strokeColor: context.appColors.surface,
          strokeWidth: 1.5,
        ),
      ),
      belowBarData: isArea
          ? BarAreaData(
              show: true,
              color: color.withValues(alpha: ChartStyle.areaAlpha(context)),
            )
          : BarAreaData(show: false),
    );
  }

  ExtraLinesData _zeroLine(BuildContext context) {
    if (spec.scale.min > BigInt.zero || spec.scale.max < BigInt.zero) {
      return const ExtraLinesData();
    }
    return ExtraLinesData(
      horizontalLines: [
        HorizontalLine(
          y: spec.scale.ratioOf(BigInt.zero),
          color: context.appColors.border,
          strokeWidth: ChartStyle.zeroLineStrokeWidth,
        ),
      ],
    );
  }
}
