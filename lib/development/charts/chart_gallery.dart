import 'package:finance_app/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

import 'chart_gallery_samples.dart';

/// Демонстрация набора графиков на статических данных.
///
/// Не подключена ни к одному маршруту и не импортируется из `lib/app/`.
/// Предназначена для ручной проверки типов и состояний во время разработки.
class ChartGallery extends StatelessWidget {
  const ChartGallery({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        _Section(
          title: 'Line',
          child: AppChart(
            type: ChartType.line,
            state: ChartState.data(ChartGallerySamples.line()),
            height: 220,
            semanticsSummary: 'Линейный график доходов за 2026 год',
          ),
        ),
        _Section(
          title: 'Area',
          child: AppChart(
            type: ChartType.area,
            state: ChartState.data(ChartGallerySamples.area()),
            height: 220,
          ),
        ),
        _Section(
          title: 'Bar',
          child: AppChart(
            type: ChartType.bar,
            state: ChartState.data(ChartGallerySamples.bar()),
            height: 240,
            showLegendValues: true,
          ),
        ),
        _Section(
          title: 'Donut',
          child: AppChart(
            type: ChartType.donut,
            state: ChartState.data(ChartGallerySamples.donut()),
            height: 260,
          ),
        ),
        _Section(
          title: 'Bar, 31 категория',
          child: AppChart(
            type: ChartType.bar,
            state: ChartState.data(ChartGallerySamples.manyPoints()),
            height: 240,
          ),
        ),
        _Section(
          title: 'Две валюты',
          child: AppChart(
            type: ChartType.line,
            state: ChartState.data(
              ChartGallerySamples.twoCurrencies(),
              warning: 'Часть счетов не сконвертирована: показаны суммы в исходных валютах.',
            ),
            height: 220,
            showLegendValues: true,
          ),
        ),
        _Section(
          title: 'Loading',
          child: AppChart(
            type: ChartType.line,
            state: const ChartState.loading(),
            height: 220,
          ),
        ),
        _Section(
          title: 'Empty',
          child: AppChart(
            type: ChartType.line,
            state: const ChartState.empty(),
            height: 220,
          ),
        ),
        _Section(
          title: 'Not applicable',
          child: AppChart(
            type: ChartType.line,
            state: const ChartState.notApplicable(),
            height: 220,
          ),
        ),
        _Section(
          title: 'Error',
          child: AppChart(
            type: ChartType.line,
            state: ChartState.error(
              details: 'Не удалось загрузить операции за период.',
              onRetry: () {},
            ),
            height: 220,
          ),
        ),
        _Section(
          title: 'Disabled',
          child: AppChart(
            type: ChartType.line,
            state: ChartState.disabled(ChartGallerySamples.line()),
            height: 220,
          ),
        ),
        _Section(
          title: 'Invalid donut',
          child: AppChart(
            type: ChartType.donut,
            state: ChartState.data(ChartGallerySamples.invalidDonut()),
            height: 220,
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: AppTypography.cardTitle.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}
