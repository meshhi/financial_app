import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/formatters/money_formatter.dart';
import '../components/app_empty_state.dart';
import '../components/app_inline_error.dart';
import '../components/app_skeleton.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';
import 'chart_axis.dart';
import 'chart_legend.dart';
import 'chart_models.dart';
import 'chart_state.dart';
import 'chart_style.dart';
import 'internal/chart_bar_body.dart';
import 'internal/chart_donut_body.dart';
import 'internal/chart_gesture_layer.dart';
import 'internal/chart_line_body.dart';

/// Публичный фасад набора графиков.
///
/// Экран выбирает тип и одно из шести состояний; набор не читает провайдеры,
/// не агрегирует операции и не принимает решений о том, какие данные показать.
class AppChart extends StatelessWidget {
  const AppChart({
    super.key,
    required this.type,
    required this.state,
    required this.height,
    this.showLegend = true,
    this.showLegendValues = false,
    this.semanticsSummary,
  });

  final ChartType type;
  final ChartState state;

  /// Высоту задаёт экран: набор не задаёт соотношение сторон.
  final double height;

  final bool showLegend;
  final bool showLegendValues;

  /// Необязательное уточнение для скринридера.
  final String? semanticsSummary;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      ChartLoadingState() => _buildLoading(context),
      ChartEmptyState(:final title, :final message) => _stateBox(
        _emptyState(context, title, message),
      ),
      ChartNotApplicableState(:final title, :final message) => _stateBox(
        _notApplicableState(context, title, message),
      ),
      ChartErrorState(:final message, :final details, :final onRetry) =>
        _stateBox(_errorState(context, message, details, onRetry)),
      ChartDisabledState(:final data, :final warning) => _buildData(
        context,
        data,
        warning: warning,
        disabled: true,
      ),
      ChartDataState(:final data, :final warning) => _buildData(
        context,
        data,
        warning: warning,
        disabled: false,
      ),
    };
  }

  Widget _stateBox(Widget child) => SizedBox(
    height: height,
    child: Center(child: child),
  );

  Widget _buildLoading(BuildContext context) {
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context);
    return Semantics(
      container: true,
      label: l10n.chartLoadingSemantics,
      child: ExcludeSemantics(
        child: SizedBox(
          height: height,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    AppSkeletonLine(width: 28, height: 10),
                    AppSkeletonLine(width: 24, height: 10),
                    AppSkeletonLine(width: 28, height: 10),
                    AppSkeletonLine(width: 20, height: 10),
                  ],
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: AppSkeleton(
                          radius: AppRadii.small,
                          color: colors.surfaceMuted,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      const AppSkeletonLine(height: 10),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _emptyState(BuildContext context, String? title, String? message) {
    final l10n = AppLocalizations.of(context);
    return AppEmptyState(
      icon: Icons.insights_outlined,
      title: title ?? l10n.chartEmptyTitle,
      message: message ?? l10n.chartEmptyMessage,
      compact: true,
    );
  }

  Widget _notApplicableState(
    BuildContext context,
    String? title,
    String? message,
  ) {
    final l10n = AppLocalizations.of(context);
    return AppEmptyState(
      icon: Icons.bar_chart_rounded,
      title: title ?? l10n.chartNotApplicableTitle,
      message: message ?? l10n.chartNotApplicableMessage,
      compact: true,
    );
  }

  Widget _errorState(
    BuildContext context,
    String? message,
    String? details,
    VoidCallback? onRetry,
  ) {
    final l10n = AppLocalizations.of(context);
    return AppInlineError(
      message: message ?? l10n.chartErrorTitle,
      details: details,
      onRetry: onRetry,
      compact: true,
    );
  }

  Widget _buildData(
    BuildContext context,
    ChartData data, {
    String? warning,
    required bool disabled,
  }) {
    final l10n = AppLocalizations.of(context);
    final issue = validateChartData(type, data);
    if (issue == ChartDataIssue.empty) {
      return _stateBox(_emptyState(context, null, null));
    }
    if (issue != null) {
      return _stateBox(
        _errorState(
          context,
          l10n.chartInvalidData,
          _issueDetails(l10n, issue),
          null,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (warning != null && warning.isNotEmpty) ...[
          _ChartWarning(message: warning),
          const SizedBox(height: AppSpacing.sm),
        ],
        Semantics(
          container: true,
          enabled: !disabled,
          label: _semanticsLabel(context, data),
          child: ExcludeSemantics(
            child: SizedBox(
              height: height,
              child: _ChartCanvas(type: type, data: data, disabled: disabled),
            ),
          ),
        ),
        if (showLegend) ...[
          const SizedBox(height: AppSpacing.sm),
          ChartLegend(type: type, data: data, showValues: showLegendValues),
        ],
      ],
    );
  }

  String _semanticsLabel(BuildContext context, ChartData data) {
    if (semanticsSummary != null && semanticsSummary!.isNotEmpty) {
      return semanticsSummary!;
    }
    final l10n = AppLocalizations.of(context);
    final typeLabel = switch (type) {
      ChartType.line => l10n.chartTypeLine,
      ChartType.bar => l10n.chartTypeBar,
      ChartType.donut => l10n.chartTypeDonut,
      ChartType.area => l10n.chartTypeArea,
    };
    return l10n.chartSemanticsLabel(
      typeLabel,
      _coverage(l10n, data),
      _values(l10n, data),
    );
  }

  String _coverage(AppLocalizations l10n, ChartData data) {
    final labels = data.series.isEmpty
        ? <String>[]
        : data.series.first.points
              .map((point) => point.label)
              .where((label) => label.isNotEmpty)
              .toList();
    if (labels.length >= 2) {
      return l10n.chartSemanticsCoverage(labels.first, labels.last);
    }
    return l10n.chartSemanticsPointCount(data.pointCount);
  }

  String _values(AppLocalizations l10n, ChartData data) {
    final parts = <String>[];
    for (final series in data.series.take(4)) {
      if (series.points.isEmpty) continue;
      final point = series.points.last;
      final pointLabel = point.label.isNotEmpty
          ? point.label
          : l10n.chartSemanticsPoint(series.points.length);
      parts.add(
        l10n.chartSemanticsValue(
          series.label,
          pointLabel,
          formatMinor(
            point.minor,
            series.currencyCode,
            series.decimalDigits,
            locale: l10n.localeName,
          ),
        ),
      );
    }
    return parts.join('; ');
  }

  String _issueDetails(AppLocalizations l10n, ChartDataIssue issue) =>
      switch (issue) {
        ChartDataIssue.empty => l10n.chartEmptyMessage,
        ChartDataIssue.donutNegativeValue => l10n.chartDonutNegativeValue,
        ChartDataIssue.donutMultipleSeries => l10n.chartDonutMultipleSeries,
        ChartDataIssue.barSeriesLengthMismatch =>
          l10n.chartBarSeriesLengthMismatch,
      };
}

class _ChartWarning extends StatelessWidget {
  const _ChartWarning({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: colors.orangeSoft,
        borderRadius: BorderRadius.circular(AppRadii.small),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, size: 16, color: colors.orange),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              message,
              style: AppTypography.caption.copyWith(color: colors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartCanvas extends StatefulWidget {
  const _ChartCanvas({
    required this.type,
    required this.data,
    required this.disabled,
  });

  final ChartType type;
  final ChartData data;
  final bool disabled;

  @override
  State<_ChartCanvas> createState() => _ChartCanvasState();
}

class _ChartCanvasState extends State<_ChartCanvas> {
  final ChartSelectionController _selection = ChartSelectionController();

  @override
  void didUpdateWidget(covariant _ChartCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.type != widget.type || oldWidget.data != widget.data) {
      _selection.value = null;
    } else if (widget.disabled && !oldWidget.disabled) {
      _selection.value = null;
    } else if (_selection.value != null &&
        _selection.value! >= widget.data.pointCount) {
      _selection.value = null;
    }
  }

  @override
  void dispose() {
    _selection.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        if (widget.type == ChartType.donut) return _buildDonut(context, size);
        return _buildAxisChart(context, size);
      },
    );
  }

  Widget _buildAxisChart(BuildContext context, Size size) {
    final l10n = AppLocalizations.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final firstSeries = widget.data.series.first;
    final count = widget.data.pointCount;
    final seriesCount = widget.data.series.length;
    final categoryLabels = firstSeries.points
        .map((point) => point.label)
        .toList();
    final includeZero = widget.type != ChartType.line;
    final dataScale = ChartValueScale.forSeries(
      widget.data.series,
      includeZero: includeZero,
    );

    final topPadding = ChartStyle.spotRadius + 2;
    final rightPadding = ChartStyle.spotRadius + 2;
    final estimatedBottom = _categoryAxisHeight(scaler);
    final estimatedPlotHeight = math.max(
      1.0,
      size.height - topPadding - estimatedBottom,
    );
    final textScale = scaler.scale(1);
    final maxTicks = (estimatedPlotHeight / (AppSpacing.lg * textScale))
        .floor()
        .clamp(2, 5);
    final ticks = ChartAxisTicks.compute(
      dataScale.min,
      dataScale.max,
      maxTicks: maxTicks,
      decimalDigits: firstSeries.decimalDigits,
    );
    final scale = ChartValueScale(min: ticks.min, max: ticks.max);
    final tickLabels = ticks.ticks
        .map(
          (tick) => ChartAxisLabelFormatter.format(
            tick,
            firstSeries.decimalDigits,
            l10n,
          ),
        )
        .toList();
    final leftReserved = _valueAxisWidth(context, tickLabels, scaler);
    final plotWidthEstimate = math.max(
      1.0,
      size.width - leftReserved - rightPadding,
    );
    final bottomReserved = _categoryAxisHeight(scaler);
    final geometry = ChartGeometry.resolve(
      size: size,
      leftReserved: leftReserved,
      bottomReserved: bottomReserved,
      topPadding: topPadding,
      rightPadding: rightPadding,
    );
    final maxLabelWidth = _maxCategoryLabelWidth(
      context,
      categoryLabels,
      scaler,
    );
    final maxLabels = ChartAxisLabels.maxLabelsFor(
      plotWidth: math.min(plotWidthEstimate, geometry.plotWidth),
      maxLabelWidth: maxLabelWidth,
      count: count,
    );
    final visibleCategories = ChartAxisLabels.selectIndices(
      categoryLabels,
      maxLabels,
    ).toSet();
    final slotWidth = count <= 0
        ? geometry.plotWidth
        : geometry.plotWidth / count;
    final barLayout = ChartBarLayout.compute(
      plotWidth: geometry.plotWidth,
      categories: count,
      series: seriesCount,
    );
    final spec = ChartAxisSpec(
      scale: scale,
      ticks: ticks,
      tickLabels: tickLabels,
      leftReserved: leftReserved,
      bottomReserved: bottomReserved,
      geometry: geometry,
      categoryLabels: categoryLabels,
      visibleCategories: visibleCategories,
      slotWidth: slotWidth,
      barLayout: barLayout,
      decimalDigits: firstSeries.decimalDigits,
    );

    final body = widget.type == ChartType.bar
        ? ChartBarBody(
            data: widget.data,
            spec: spec,
            disabled: widget.disabled,
            selection: _selection,
          )
        : ChartLineBody(
            data: widget.data,
            spec: spec,
            isArea: widget.type == ChartType.area,
            disabled: widget.disabled,
          );

    return ChartGestureLayer(
      enabled: !widget.disabled,
      enableDrag: true,
      onTap: (position) => _handleAxisTap(
        position,
        geometry,
        count,
        barLayout,
        isBar: widget.type == ChartType.bar,
      ),
      onDragUpdate: (position) => _handleAxisDrag(
        position,
        geometry,
        count,
        barLayout,
        isBar: widget.type == ChartType.bar,
      ),
      onDragEnd: _clearSelection,
      onDragCancel: _clearSelection,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.only(top: topPadding, right: rightPadding),
              child: body,
            ),
          ),
          ValueListenableBuilder<int?>(
            valueListenable: _selection,
            builder: (context, selected, _) {
              if (selected == null || selected < 0 || selected >= count) {
                return const SizedBox.shrink();
              }
              return _AxisTooltip(
                type: widget.type,
                data: widget.data,
                spec: spec,
                selected: selected,
                size: size,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDonut(BuildContext context, Size size) {
    final series = widget.data.series.first;
    final total = series.points.fold(
      BigInt.zero,
      (sum, point) => sum + point.minor,
    );
    final shares = total == BigInt.zero
        ? List<BigInt>.filled(series.points.length, BigInt.zero)
        : series.points
              .map((point) => point.minor * BigInt.from(1 << 20) ~/ total)
              .toList();
    final geometry = ChartDonutGeometry.resolve(size);
    final body = ChartDonutBody(
      data: widget.data,
      shares: shares,
      geometry: geometry,
      disabled: widget.disabled,
      selection: _selection,
    );
    return ChartGestureLayer(
      enabled: !widget.disabled,
      enableDrag: false,
      onTap: (position) {
        final index = geometry.hitTest(position, shares);
        if (index == null) {
          _clearSelection();
        } else {
          _selection.value = index;
        }
      },
      onDragUpdate: (_) {},
      onDragEnd: _clearSelection,
      onDragCancel: _clearSelection,
      child: Stack(
        children: [
          Positioned.fill(child: body),
          ValueListenableBuilder<int?>(
            valueListenable: _selection,
            builder: (context, selected, _) {
              if (selected == null ||
                  selected < 0 ||
                  selected >= shares.length) {
                return const SizedBox.shrink();
              }
              return _DonutTooltip(
                data: widget.data,
                geometry: geometry,
                shares: shares,
                selected: selected,
                size: size,
              );
            },
          ),
        ],
      ),
    );
  }

  void _handleAxisTap(
    Offset position,
    ChartGeometry geometry,
    int count,
    ChartBarLayout barLayout, {
    required bool isBar,
  }) {
    if (count <= 0) return;
    final index = isBar
        ? geometry.slotAt(position.dx, count)
        : geometry.indexAt(position.dx, count);
    final center = isBar
        ? geometry.barCenter(index, barLayout)
        : geometry.xForIndex(index, count);
    if ((position.dx - center).abs() > ChartStyle.touchSlop) {
      _clearSelection();
    } else {
      _selection.value = index;
    }
  }

  void _handleAxisDrag(
    Offset position,
    ChartGeometry geometry,
    int count,
    ChartBarLayout barLayout, {
    required bool isBar,
  }) {
    if (count <= 0) return;
    _selection.value = isBar
        ? geometry.slotAt(position.dx, count)
        : geometry.indexAt(position.dx, count);
  }

  void _clearSelection() {
    if (_selection.value != null) {
      _selection.value = null;
    }
  }

  double _categoryAxisHeight(TextScaler scaler) {
    final height = ChartAxisLabels.measureHeight(
      '0',
      AppTypography.caption,
      scaler,
    );
    return (height + AppSpacing.xs).clamp(
      ChartStyle.minCategoryAxisHeight * scaler.scale(1),
      ChartStyle.maxCategoryAxisHeight * scaler.scale(1),
    );
  }

  double _valueAxisWidth(
    BuildContext context,
    List<String> labels,
    TextScaler scaler,
  ) {
    final style = ChartAxisLabels.axisStyle(context.appColors.textSecondary);
    var maxWidth = 0.0;
    for (final label in labels) {
      maxWidth = math.max(
        maxWidth,
        ChartAxisLabels.measureWidth(label, style, scaler),
      );
    }
    return (maxWidth + AppSpacing.xs).clamp(
      ChartStyle.minValueAxisWidth * scaler.scale(1),
      ChartStyle.maxValueAxisWidth * scaler.scale(1),
    );
  }

  double _maxCategoryLabelWidth(
    BuildContext context,
    List<String> labels,
    TextScaler scaler,
  ) {
    final style = AppTypography.caption;
    var maxWidth = 0.0;
    for (final label in labels) {
      maxWidth = math.max(
        maxWidth,
        ChartAxisLabels.measureWidth(label, style, scaler),
      );
    }
    return maxWidth;
  }
}

class _AxisTooltip extends StatelessWidget {
  const _AxisTooltip({
    required this.type,
    required this.data,
    required this.spec,
    required this.selected,
    required this.size,
  });

  final ChartType type;
  final ChartData data;
  final ChartAxisSpec spec;
  final int selected;
  final Size size;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final seriesList = data.series;
    final pointLabels = seriesList.isEmpty
        ? <String>[]
        : seriesList.first.points.map((point) => point.label).toList();
    final pointLabel =
        selected < pointLabels.length && pointLabels[selected].isNotEmpty
        ? pointLabels[selected]
        : l10n.chartSemanticsPoint(selected + 1);
    final isBar = type == ChartType.bar;
    final anchorX = isBar
        ? spec.geometry.barCenter(selected, spec.barLayout)
        : spec.geometry.xForIndex(selected, data.pointCount);
    var topRatio = 0.0;
    for (final series in seriesList) {
      if (selected < series.points.length) {
        topRatio = math.max(
          topRatio,
          spec.scale.ratioOf(series.points[selected].minor),
        );
      }
    }
    final anchorY = spec.geometry.yForRatio(topRatio);
    final lines = <String>[];
    if (seriesList.length == 1) {
      final series = seriesList.first;
      lines.add(
        l10n.chartTooltipPoint(
          pointLabel,
          formatMinor(
            series.points[selected].minor,
            series.currencyCode,
            series.decimalDigits,
            locale: l10n.localeName,
          ),
        ),
      );
    } else {
      for (final series in seriesList) {
        if (selected >= series.points.length) continue;
        lines.add(
          l10n.chartTooltipSeriesPoint(
            series.label,
            pointLabel,
            formatMinor(
              series.points[selected].minor,
              series.currencyCode,
              series.decimalDigits,
              locale: l10n.localeName,
            ),
          ),
        );
      }
    }
    final left = (anchorX - ChartStyle.tooltipMaxWidth / 2)
        .clamp(
          ChartStyle.tooltipEdge,
          math.max(
            ChartStyle.tooltipEdge,
            size.width - ChartStyle.tooltipMaxWidth - ChartStyle.tooltipEdge,
          ),
        )
        .toDouble();
    final estimatedHeight = _TooltipCard.estimatedHeight(lines.length);
    final topCandidate = anchorY - ChartStyle.tooltipGap - estimatedHeight;
    final maxTop = math.max(
      ChartStyle.tooltipEdge,
      size.height - estimatedHeight - ChartStyle.tooltipEdge,
    );
    final top = topCandidate < ChartStyle.tooltipEdge
        ? (anchorY + ChartStyle.tooltipGap)
              .clamp(ChartStyle.tooltipEdge, maxTop)
              .toDouble()
        : topCandidate.clamp(ChartStyle.tooltipEdge, maxTop).toDouble();
    return Positioned(
      left: left,
      top: top,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: ChartStyle.tooltipMaxWidth),
        child: _TooltipCard(lines: lines),
      ),
    );
  }
}

class _DonutTooltip extends StatelessWidget {
  const _DonutTooltip({
    required this.data,
    required this.geometry,
    required this.shares,
    required this.selected,
    required this.size,
  });

  final ChartData data;
  final ChartDonutGeometry geometry;
  final List<BigInt> shares;
  final int selected;
  final Size size;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final series = data.series.first;
    final point = series.points[selected];
    final pointLabel = point.label.isEmpty
        ? l10n.chartSemanticsPoint(selected + 1)
        : point.label;
    final amount = formatMinor(
      point.minor,
      series.currencyCode,
      series.decimalDigits,
      locale: l10n.localeName,
    );
    final line = series.label.isEmpty
        ? l10n.chartTooltipPoint(pointLabel, amount)
        : l10n.chartTooltipSeriesPoint(series.label, pointLabel, amount);
    final anchor = geometry.sectionAnchor(selected, shares);
    final left = (anchor.dx - ChartStyle.tooltipMaxWidth / 2)
        .clamp(
          ChartStyle.tooltipEdge,
          math.max(
            ChartStyle.tooltipEdge,
            size.width - ChartStyle.tooltipMaxWidth - ChartStyle.tooltipEdge,
          ),
        )
        .toDouble();
    final top =
        (anchor.dy - _TooltipCard.estimatedHeight(1) - ChartStyle.tooltipGap)
            .clamp(
              ChartStyle.tooltipEdge,
              math.max(
                ChartStyle.tooltipEdge,
                size.height -
                    _TooltipCard.estimatedHeight(1) -
                    ChartStyle.tooltipEdge,
              ),
            )
            .toDouble();
    return Positioned(
      left: left,
      top: top,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: ChartStyle.tooltipMaxWidth),
        child: _TooltipCard(lines: [line]),
      ),
    );
  }
}

class _TooltipCard extends StatelessWidget {
  const _TooltipCard({required this.lines});

  final List<String> lines;

  /// Оценка высоты для позиционирования внутри области графика.
  ///
  /// Точная высота зависит от переноса строк, поэтому используется верхняя
  /// граница по типографической шкале; карточка не выходит за пределы `Stack`.
  static double estimatedHeight(int lineCount) {
    if (lineCount <= 0) return 0;
    return lineCount * AppSpacing.lg +
        (lineCount - 1) * AppSpacing.xxs +
        AppSpacing.xs * 2;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: colors.blackSurface,
        borderRadius: BorderRadius.circular(AppRadii.small),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var index = 0; index < lines.length; index++) ...[
            if (index > 0) const SizedBox(height: AppSpacing.xxs),
            Text(
              lines[index],
              style: AppTypography.caption.copyWith(color: colors.onPrimary),
            ),
          ],
        ],
      ),
    );
  }
}
