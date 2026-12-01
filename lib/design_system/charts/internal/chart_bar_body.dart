import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/widgets.dart';

import '../../tokens/app_colors.dart';
import '../../tokens/app_radii.dart';
import '../chart_axis.dart';
import '../chart_models.dart';
import '../chart_style.dart';
import 'chart_gesture_layer.dart';
import 'chart_line_body.dart';

/// Тело Bar с группированными столбцами.
///
/// Столбцы одной категории раскладываются через [ChartBarLayout] и не
/// пересекаются; выбранный столбец получает рамку без перестройки всего экрана.
class ChartBarBody extends StatelessWidget {
  const ChartBarBody({
    super.key,
    required this.data,
    required this.spec,
    required this.disabled,
    required this.selection,
  });

  final ChartData data;
  final ChartAxisSpec spec;
  final bool disabled;
  final ChartSelectionController selection;

  @override
  Widget build(BuildContext context) {
    final count = data.pointCount;
    final layout = spec.barLayout;
    return ValueListenableBuilder<int?>(
      valueListenable: selection,
      builder: (context, selected, _) {
        return BarChart(
          BarChartData(
            minY: 0,
            maxY: 1,
            alignment: BarChartAlignment.start,
            groupsSpace: layout.groupsSpace,
            barTouchData: BarTouchData(enabled: false),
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
            barGroups: [
              for (var category = 0; category < count; category++)
                BarChartGroupData(
                  x: category,
                  barsSpace: layout.barsSpace,
                  barRods: [
                    for (var index = 0; index < data.series.length; index++)
                      _rod(
                        context,
                        data.series[index],
                        index,
                        category,
                        selected,
                      ),
                  ],
                ),
            ],
          ),
          duration: ChartMotion.durationOf(context),
          curve: ChartMotion.curve,
        );
      },
    );
  }

  BarChartRodData _rod(
    BuildContext context,
    ChartSeries series,
    int index,
    int category,
    int? selected,
  ) {
    final value = series.points[category].minor;
    final ratio = spec.scale.ratioOf(value);
    final hasZero =
        spec.scale.min <= BigInt.zero && spec.scale.max >= BigInt.zero;
    final zeroRatio = hasZero ? spec.scale.ratioOf(BigInt.zero) : 0.0;
    var from = math.min(zeroRatio, ratio);
    var to = math.max(zeroRatio, ratio);
    if (value != BigInt.zero && spec.geometry.plotHeight > 0) {
      final minRatio = ChartStyle.minBarHeight / spec.geometry.plotHeight;
      if (to - from < minRatio) {
        if (ratio >= zeroRatio) {
          to = from + minRatio;
        } else {
          from = to - minRatio;
        }
      }
    }
    final color = disabled
        ? ChartPalette.resolveDisabled(context, index: index, tone: series.tone)
        : ChartPalette.resolve(context, index: index, tone: series.tone);
    final isSelected = selected == category;
    return BarChartRodData(
      fromY: from.clamp(0.0, 1.0),
      toY: to.clamp(0.0, 1.0),
      color: color,
      width: spec.barLayout.barWidth,
      borderRadius: BorderRadius.circular(AppRadii.small),
      borderSide: isSelected
          ? BorderSide(color: context.appColors.textPrimary, width: 1.5)
          : BorderSide.none,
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
