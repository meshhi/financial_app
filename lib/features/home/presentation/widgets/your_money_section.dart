import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/formatters/money_formatter.dart';
import '../../domain/home_money_summary.dart';

class YourMoneySection extends StatelessWidget {
  const YourMoneySection({
    super.key,
    required this.summary,
    required this.onDetails,
    required this.onRetry,
  });

  final AsyncValue<HomeMoneySummary> summary;
  final VoidCallback onDetails;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(
          title: l10n.homeYourMoneyTitle,
          showInfo: true,
          infoText: l10n.homeYourMoneyInfo,
          actionLabel: l10n.homeDetailsAction,
          onAction: onDetails,
        ),
        const SizedBox(height: AppSpacing.md),
        summary.when(
          skipLoadingOnRefresh: true,
          skipLoadingOnReload: true,
          loading: () => const _SummarySkeleton(),
          error: (error, stack) => AppInlineError(
            message: l10n.homeSummaryError,
            details: l10n.homeSummaryErrorDetails,
            onRetry: onRetry,
          ),
          data: (data) => Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: IncomeExpenseSummaryCard(
                  label: l10n.homeIncome,
                  icon: Icons.south_west_rounded,
                  accentColor: context.appColors.blue,
                  amount: formatMinor(
                    data.incomeMinor,
                    data.currencyCode,
                    data.decimalDigits,
                    locale: l10n.localeName,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: IncomeExpenseSummaryCard(
                  label: l10n.homeExpenses,
                  icon: Icons.north_east_rounded,
                  accentColor: context.appColors.expense,
                  amount: formatMinor(
                    data.expenseMinor,
                    data.currencyCode,
                    data.decimalDigits,
                    locale: l10n.localeName,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SummarySkeleton extends StatelessWidget {
  const _SummarySkeleton();

  @override
  Widget build(BuildContext context) {
    return const Row(
      key: Key('home-your-money-skeleton'),
      children: [
        Expanded(child: _SummaryCardSkeleton()),
        SizedBox(width: 10),
        Expanded(child: _SummaryCardSkeleton()),
      ],
    );
  }
}

class _SummaryCardSkeleton extends StatelessWidget {
  const _SummaryCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return const AppCard(
      padding: EdgeInsets.all(14),
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSkeleton(width: 36, height: 36, radius: 12),
          SizedBox(height: 14),
          AppSkeleton(width: 54, height: 11, radius: 5),
          SizedBox(height: 8),
          AppSkeleton(width: 92, height: 20, radius: 6),
        ],
      ),
    );
  }
}
