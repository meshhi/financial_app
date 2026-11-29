import 'package:finance_app/app/navigation/back_navigation.dart';
import 'package:finance_app/design_system/design_system.dart';
import 'package:finance_app/features/accounts/accounts.dart';
import 'package:finance_app/features/currencies/currencies.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/localization/error_labels.dart';

class OverviewScreen extends ConsumerWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balances = ref.watch(accountBalancesProvider);
    final currencies = ref.watch(currenciesProvider);
    final l10n = AppLocalizations.of(context);

    return AppScaffold(
      appBar: AppBar(
        leading: navigationBackLeading(context),
        title: Text(l10n.overviewTitle),
      ),
      floatingActionButton: FloatingAddButton(
        onPressed: () => context.push('/transactions/new?kind=expense'),
      ),
      body: AppConstrainedListView(
        children: [
          AppSectionHeader(title: l10n.overviewQuickActionsTitle),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              AppSecondaryButton(
                label: l10n.transactionKindIncome,
                icon: Icons.south_west_rounded,
                onPressed: () => context.push('/transactions/new?kind=income'),
              ),
              AppSecondaryButton(
                label: l10n.transactionKindExpense,
                icon: Icons.north_east_rounded,
                onPressed: () => context.push('/transactions/new?kind=expense'),
              ),
              AppSecondaryButton(
                label: l10n.transactionKindTransfer,
                icon: Icons.swap_horiz_rounded,
                onPressed: () =>
                    context.push('/transactions/new?kind=transfer'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.section),
          AppSectionHeader(title: l10n.overviewBalancesByCurrencyTitle),
          const SizedBox(height: AppSpacing.sm),
          ...switch (balances) {
            AsyncError(:final error) => [
              AppInlineError(
                message: l10n.accountsLoadError,
                details: localizedError(error, l10n),
                onRetry: () => ref.invalidate(accountBalancesProvider),
              ),
            ],
            AsyncData(:final value) when value.isEmpty => [
              AppCard(child: Text(l10n.overviewEmptyBalances)),
            ],
            AsyncData(:final value) => [
              for (final entry in _totals(value).entries) ...[
                AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      Text(
                        entry.key,
                        style: AppTypography.cardTitle.copyWith(
                          color: context.appColors.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      MoneyAmount(
                        minor: entry.value,
                        currencyCode: entry.key,
                        decimalDigits: digitsFor(currencies, entry.key),
                        locale: l10n.localeName,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
              ],
            ],
            _ => const [AppCard(child: AppSkeleton(height: 14))],
          },
        ],
      ),
    );
  }

  Map<String, BigInt> _totals(List<AccountBalance> items) {
    final totals = <String, BigInt>{};
    for (final item in items) {
      totals[item.account.currencyCode] =
          (totals[item.account.currencyCode] ?? BigInt.zero) +
          item.balanceMinor;
    }
    return totals;
  }
}
