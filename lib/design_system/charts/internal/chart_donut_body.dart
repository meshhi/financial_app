import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/widgets.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/formatters/money_formatter.dart';
import '../../tokens/app_colors.dart';
import '../../tokens/app_typography.dart';
import '../chart_models.dart';
import '../chart_style.dart';
import 'chart_gesture_layer.dart';

/// Тело Donut: доли одной серии и точная сумма в центре.
///
/// `PieChartSectionData.value` — геометрический вес из `BigInt`, а не деньги.
class ChartDonutBody extends StatelessWidget {
  const ChartDonutBody({
    super.key,
    required this.data,
    required this.shares,
    required this.geometry,
    required this.disabled,
    required this.selection,
  });

  final ChartData data;
  final List<BigInt> shares;
  final ChartDonutGeometry geometry;
  final bool disabled;
  final ChartSelectionController selection;

  @override
  Widget build(BuildContext context) {
    final series = data.series.first;
    final l10n = AppLocalizations.of(context);
    final total = series.points.fold(
      BigInt.zero,
      (sum, point) => sum + point.minor,
    );
    final totalText = l10n.chartDonutTotal(
      formatMinor(
        total,
        series.currencyCode,
        series.decimalDigits,
        locale: l10n.localeName,
      ),
    );
    return Stack(
      alignment: Alignment.center,
      children: [
        ValueListenableBuilder<int?>(
          valueListenable: selection,
          builder: (context, selected, _) {
            return PieChart(
              PieChartData(
                centerSpaceRadius: geometry.innerRadius,
                sectionsSpace: ChartStyle.donutSectionGap,
                startDegreeOffset: -90,
                pieTouchData: PieTouchData(enabled: false),
                borderData: FlBorderData(show: false),
                sections: [
                  for (var index = 0; index < series.points.length; index++)
                    PieChartSectionData(
                      value: shares[index].toDouble(),
                      color: disabled
                          ? ChartPalette.resolveDisabled(context, index: index)
                          : ChartPalette.resolve(context, index: index),
                      radius: selected == index
                          ? ChartStyle.donutSelectedRingWidth
                          : ChartStyle.donutRingWidth,
                      showTitle: false,
                      borderSide: selected == index
                          ? BorderSide(
                              color: context.appColors.onPrimary,
                              width: 2,
                            )
                          : BorderSide.none,
                    ),
                ],
              ),
              duration: ChartMotion.durationOf(context),
              curve: ChartMotion.curve,
            );
          },
        ),
        IgnorePointer(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: math.max(0, geometry.innerRadius * 1.7),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                totalText,
                textAlign: TextAlign.center,
                style: AppTypography.label.copyWith(
                  color: context.appColors.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
