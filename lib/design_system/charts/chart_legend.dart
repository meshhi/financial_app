import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/formatters/money_formatter.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';
import 'chart_models.dart';
import 'chart_style.dart';

/// Легенда серий (Line/Area/Bar) или категорий (Donut).
///
/// Цвет не является единственным носителем смысла: каждая строка подписана
/// и содержит код валюты.
class ChartLegend extends StatelessWidget {
  const ChartLegend({
    super.key,
    required this.type,
    required this.data,
    this.showValues = false,
  });

  final ChartType type;
  final ChartData data;
  final bool showValues;

  @override
  Widget build(BuildContext context) {
    final entries = _entries(context);
    if (entries.isEmpty) return const SizedBox.shrink();
    return Semantics(
      container: true,
      child: Wrap(
        spacing: ChartStyle.legendItemGap,
        runSpacing: ChartStyle.legendRowGap,
        children: [for (final entry in entries) _LegendItem(entry: entry)],
      ),
    );
  }

  List<_LegendEntry> _entries(BuildContext context) {
    if (data.series.isEmpty) return const [];
    final l10n = AppLocalizations.of(context);
    if (type == ChartType.donut) {
      final series = data.series.first;
      return [
        for (var index = 0; index < series.points.length; index++)
          _LegendEntry(
            color: ChartPalette.resolve(context, index: index),
            label: series.points[index].label.isEmpty
                ? l10n.chartSemanticsPoint(index + 1)
                : series.points[index].label,
            currencyCode: series.currencyCode,
            valueText: showValues
                ? formatMinor(
                    series.points[index].minor,
                    series.currencyCode,
                    series.decimalDigits,
                    locale: l10n.localeName,
                  )
                : null,
          ),
      ];
    }
    return [
      for (var index = 0; index < data.series.length; index++)
        _LegendEntry(
          color: ChartPalette.resolve(
            context,
            index: index,
            tone: data.series[index].tone,
          ),
          label: data.series[index].label,
          currencyCode: data.series[index].currencyCode,
          valueText: showValues && data.series[index].points.isNotEmpty
              ? formatMinor(
                  data.series[index].points.last.minor,
                  data.series[index].currencyCode,
                  data.series[index].decimalDigits,
                  locale: l10n.localeName,
                )
              : null,
        ),
    ];
  }
}

class _LegendEntry {
  const _LegendEntry({
    required this.color,
    required this.label,
    required this.currencyCode,
    this.valueText,
  });

  final Color color;
  final String label;
  final String currencyCode;
  final String? valueText;
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.entry});

  final _LegendEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final label = l10n.chartLegendLabel(entry.label, entry.currencyCode);
    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: ChartStyle.legendDotSize,
              height: ChartStyle.legendDotSize,
              decoration: BoxDecoration(
                color: entry.color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ),
            if (entry.valueText != null) ...[
              const SizedBox(width: AppSpacing.xs),
              Text(
                entry.valueText!,
                style: AppTypography.caption.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
