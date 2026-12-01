import 'package:finance_app/app/navigation/back_navigation.dart';
import 'package:finance_app/design_system/design_system.dart';
import 'package:finance_app/features/analytics/application/report_providers.dart';
import 'package:finance_app/features/analytics/domain/analytics_service.dart';
import 'package:finance_app/features/analytics/domain/daily_flow_breakdown.dart';
import 'package:finance_app/features/currencies/currencies.dart';
import 'package:finance_app/features/home/home.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../shared/formatters/money_formatter.dart';
import '../../../shared/localization/error_labels.dart';

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  ChartType _chartType = ChartType.line;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final period = ref.watch(homePeriodProvider);
    final now = ref.watch(clockProvider)();
    final summary = ref.watch(homeSummaryProvider);
    final breakdown = ref.watch(reportExpensesProvider);
    final dynamics = ref.watch(reportDynamicsProvider);

    return AppScaffold(
      appBar: AppBar(
        leading: navigationBackLeading(context),
        title: Text(l10n.navReport),
      ),
      body: AppConstrainedListView(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.periodSelectTooltip,
                  style: AppTypography.label.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
              AppPeriodSelector<HomePeriod>(
                label: period.label(now, locale: l10n.localeName),
                selected: period,
                options: [
                  for (final value in HomePeriod.values)
                    AppPeriodOption(
                      value: value,
                      label: value.label(now, locale: l10n.localeName),
                    ),
                ],
                onSelected: (value) =>
                    ref.read(homePeriodProvider.notifier).select(value),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _SummarySection(summary: summary),
          const SizedBox(height: AppSpacing.section),
          AppSectionHeader(title: l10n.reportDynamicsTitle),
          const SizedBox(height: AppSpacing.sm),
          SegmentedButton<ChartType>(
            segments: [
              ButtonSegment(
                value: ChartType.line,
                label: Text(l10n.chartTypeLine),
              ),
              ButtonSegment(
                value: ChartType.area,
                label: Text(l10n.chartTypeArea),
              ),
              ButtonSegment(
                value: ChartType.bar,
                label: Text(l10n.chartTypeBar),
              ),
            ],
            selected: {_chartType},
            onSelectionChanged: (selection) {
              setState(() => _chartType = selection.first);
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          _DynamicsChart(
            stateValue: dynamics,
            type: _chartType,
            period: period,
            now: now,
            l10nPeriodLabel: period.label(now, locale: l10n.localeName),
          ),
          const SizedBox(height: AppSpacing.section),
          AppSectionHeader(title: l10n.reportExpensesStructureTitle),
          const SizedBox(height: AppSpacing.sm),
          _DonutChart(stateValue: breakdown),
          const SizedBox(height: AppSpacing.section),
          AppSectionHeader(title: l10n.reportCategoriesTitle),
          const SizedBox(height: AppSpacing.sm),
          _CategoriesSection(state: breakdown),
        ],
      ),
    );
  }
}

class _DynamicsChart extends ConsumerWidget {
  const _DynamicsChart({
    required this.stateValue,
    required this.type,
    required this.period,
    required this.now,
    required this.l10nPeriodLabel,
  });

  final AsyncValue<List<DailyFlowBreakdown>> stateValue;
  final ChartType type;
  final HomePeriod period;
  final DateTime now;
  final String l10nPeriodLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final currencies =
        ref.watch(currenciesProvider).value ?? const <Currency>[];

    int digitsFor(String code) {
      for (final currency in currencies) {
        if (currency.code == code) return currency.decimalDigits;
      }
      return 2;
    }

    ChartState state;
    switch (stateValue) {
      case AsyncLoading():
        state = const ChartState.loading();
      case AsyncError(:final error):
        state = ChartState.error(
          message: l10n.reportDynamicsError,
          details: localizedError(error, l10n),
          onRetry: () => ref.invalidate(reportDynamicsProvider),
        );
      case AsyncData(:final value):
        if (value.isEmpty) {
          state = const ChartState.empty();
        } else {
          final currencyCode = value.first.currencyCode;
          final digits = digitsFor(currencyCode);
          final incomePoints = value
              .map(
                (day) => ChartPoint(
                  label: day.date.day.toString(),
                  minor: day.incomeMinor,
                ),
              )
              .toList();
          final expensePoints = value
              .map(
                (day) => ChartPoint(
                  label: day.date.day.toString(),
                  minor: day.expenseMinor,
                ),
              )
              .toList();
          final netPoints = value
              .map(
                (day) => ChartPoint(
                  label: day.date.day.toString(),
                  minor: day.netMinor,
                ),
              )
              .toList();
          final data = ChartData(
            series: [
              ChartSeries(
                id: 'income',
                label: l10n.homeIncome,
                currencyCode: currencyCode,
                decimalDigits: digits,
                points: incomePoints,
                tone: ChartSeriesTone.income,
              ),
              ChartSeries(
                id: 'expense',
                label: l10n.homeExpenses,
                currencyCode: currencyCode,
                decimalDigits: digits,
                points: expensePoints,
                tone: ChartSeriesTone.expense,
              ),
              ChartSeries(
                id: 'net',
                label: l10n.reportNetFlow,
                currencyCode: currencyCode,
                decimalDigits: digits,
                points: netPoints,
                tone: ChartSeriesTone.brand,
              ),
            ],
            periodLabel: l10nPeriodLabel,
          );
          state = ChartState.data(data);
        }
    }

    final semantics = l10n.reportDynamicsSemantics(l10nPeriodLabel);

    return AppChart(
      type: type,
      state: state,
      height: 220,
      semanticsSummary: semantics,
    );
  }
}

class _DonutChart extends ConsumerWidget {
  const _DonutChart({required this.stateValue});

  final AsyncValue<ExpenseBreakdown> stateValue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final currencies =
        ref.watch(currenciesProvider).value ?? const <Currency>[];

    int digitsFor(String code) {
      for (final currency in currencies) {
        if (currency.code == code) return currency.decimalDigits;
      }
      return 2;
    }

    ChartState state;
    switch (stateValue) {
      case AsyncLoading():
        state = const ChartState.loading();
      case AsyncError(:final error):
        state = ChartState.error(
          message: l10n.reportExpensesError,
          details: localizedError(error, l10n),
          onRetry: () => ref.invalidate(reportExpensesProvider),
        );
      case AsyncData(:final value):
        final nonZero = value.categories
            .where((item) => item.amountMinor != BigInt.zero)
            .toList();
        if (nonZero.isEmpty) {
          state = const ChartState.empty();
        } else {
          final currencyCode = nonZero.first.currencyCode;
          final digits = digitsFor(currencyCode);
          final points = nonZero
              .map(
                (item) => ChartPoint(
                  label: item.categoryId == null || item.label.isEmpty
                      ? l10n.categoryNone
                      : item.label,
                  minor: item.amountMinor,
                ),
              )
              .toList();
          final data = ChartData(
            series: [
              ChartSeries(
                id: 'expenses',
                label: l10n.homeExpenses,
                currencyCode: currencyCode,
                decimalDigits: digits,
                points: points,
              ),
            ],
          );
          state = ChartState.data(data);
        }
    }

    return AppChart(type: ChartType.donut, state: state, height: 220);
  }
}

class _SummarySection extends ConsumerWidget {
  const _SummarySection({required this.summary});

  final AsyncValue<HomeMoneySummary> summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: l10n.reportSummaryTitle),
        const SizedBox(height: AppSpacing.sm),
        switch (summary) {
          AsyncError(:final error) => AppInlineError(
            message: l10n.reportSummaryError,
            details: localizedError(error, l10n),
            onRetry: () => ref.invalidate(homeSummaryProvider),
          ),
          AsyncData(:final value) => Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: IncomeExpenseSummaryCard(
                      label: l10n.homeIncome,
                      icon: Icons.arrow_downward_rounded,
                      accentColor: colors.blue,
                      amount: _amount(value.incomeMinor, value, l10n),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: IncomeExpenseSummaryCard(
                      label: l10n.homeExpenses,
                      icon: Icons.arrow_upward_rounded,
                      accentColor: colors.expense,
                      amount: _amount(value.expenseMinor, value, l10n),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: IncomeExpenseSummaryCard(
                      label: l10n.reportNet,
                      icon: Icons.account_balance_wallet_rounded,
                      accentColor: colors.primary,
                      amount: _amount(value.netFlowMinor, value, l10n),
                    ),
                  ),
                ],
              ),
              if (value.hasConversionGaps)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 16,
                        color: colors.textSecondary,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          l10n.homeUnconvertedWarning(
                            value.unconvertedAccountCount +
                                value.unconvertedTransactionCount,
                          ),
                          style: AppTypography.caption.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          _ => Row(
            children: [
              for (var index = 0; index < 3; index++) ...[
                if (index > 0) const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: const [
                        AppSkeleton(width: 36, height: 36, radius: 18),
                        SizedBox(height: AppSpacing.md),
                        AppSkeleton(width: 64, height: 12),
                        SizedBox(height: AppSpacing.xs),
                        AppSkeleton(width: 92, height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        },
      ],
    );
  }

  String _amount(
    BigInt minor,
    HomeMoneySummary summary,
    AppLocalizations l10n,
  ) {
    final sign = minor.isNegative ? '−' : '';
    final formatted = formatMinor(
      minor.abs(),
      summary.currencyCode,
      summary.decimalDigits,
      locale: l10n.localeName,
    );
    return '$sign$formatted';
  }
}

class _CategoriesSection extends ConsumerWidget {
  const _CategoriesSection({required this.state});

  final AsyncValue<ExpenseBreakdown> state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final currencies = ref.watch(currenciesProvider);

    return switch (state) {
      AsyncError(:final error) => AppInlineError(
        message: l10n.reportExpensesError,
        details: localizedError(error, l10n),
        onRetry: () => ref.invalidate(reportExpensesProvider),
      ),
      AsyncData(:final value) when value.categories.isEmpty => AppEmptyState(
        icon: Icons.pie_chart_outline_rounded,
        title: l10n.reportNoExpenses,
        message: l10n.homeYourMoneyInfo,
      ),
      AsyncData(:final value) => Column(
        children: [
          if (value.unconvertedCount > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Text(
                l10n.homeUnconvertedWarning(value.unconvertedCount),
                style: AppTypography.caption.copyWith(
                  color: context.appColors.textSecondary,
                ),
              ),
            ),
          ...value.categories.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _CategoryCard(
                item: item,
                max: value.categories.first.amountMinor,
                digits: digitsFor(currencies, item.currencyCode),
              ),
            ),
          ),
        ],
      ),
      _ => Column(
        children: [
          for (var index = 0; index < 3; index++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: const [
                    AppSkeleton(width: 120, height: 14),
                    SizedBox(height: AppSpacing.sm),
                    AppSkeleton(height: 8, radius: 4),
                  ],
                ),
              ),
            ),
        ],
      ),
    };
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.item,
    required this.max,
    required this.digits,
  });

  final CategoryTotal item;
  final BigInt max;
  final int digits;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final index = item.categoryId?.hashCode ?? 0;
    final colors = context.appColors;
    final palette = [
      colors.primary,
      colors.orange,
      colors.blue,
      colors.income,
      colors.expense,
      colors.primaryDeep,
    ];
    final accent = palette[index.abs() % palette.length];
    final share = max == BigInt.zero
        ? 0.0
        : item.amountMinor.toDouble() / max.toDouble();

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppIconContainer(icon: Icons.category_rounded, color: accent),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  item.categoryId == null || item.label.isEmpty
                      ? l10n.categoryNone
                      : item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.cardTitle.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              MoneyAmount(
                minor: item.amountMinor,
                currencyCode: item.currencyCode,
                decimalDigits: digits,
                locale: l10n.localeName,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppProgressBar(
            value: share.clamp(0.0, 1.0),
            color: accent,
            trackColor: colors.surfaceMuted,
          ),
        ],
      ),
    );
  }
}
