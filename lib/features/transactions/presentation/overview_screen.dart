import 'package:finance_app/features/accounts/accounts.dart';
import 'package:finance_app/features/currencies/currencies.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/formatters/money_formatter.dart';
import '../../../shared/localization/error_labels.dart';

class OverviewScreen extends ConsumerWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balances = ref.watch(accountBalancesProvider);
    final currencies = ref.watch(currenciesProvider);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.overviewTitle)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/transactions/new?kind=expense'),
        child: const Icon(Icons.add),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            l10n.overviewQuickActionsTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              FilledButton(
                onPressed: () => context.go('/transactions/new?kind=income'),
                child: Text(l10n.transactionKindIncome),
              ),
              FilledButton(
                onPressed: () => context.go('/transactions/new?kind=expense'),
                child: Text(l10n.transactionKindExpense),
              ),
              OutlinedButton(
                onPressed: () => context.go('/transactions/new?kind=transfer'),
                child: Text(l10n.transactionKindTransfer),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            l10n.overviewBalancesByCurrencyTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          balances.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Text(localizedError(error, l10n)),
            data: (items) {
              if (items.isEmpty) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(l10n.overviewEmptyBalances),
                  ),
                );
              }
              final totals = <String, BigInt>{};
              for (final item in items) {
                totals[item.account.currencyCode] =
                    (totals[item.account.currencyCode] ?? BigInt.zero) +
                    item.balanceMinor;
              }
              return Column(
                children: totals.entries.map((entry) {
                  final digits = digitsFor(currencies, entry.key);
                  return Card(
                    child: ListTile(
                      title: Text(entry.key),
                      trailing: Text(
                        formatMinor(
                          entry.value,
                          entry.key,
                          digits,
                          locale: l10n.localeName,
                        ),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
