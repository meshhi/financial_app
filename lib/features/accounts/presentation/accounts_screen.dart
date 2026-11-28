import 'package:finance_app/features/accounts/accounts.dart';
import 'package:finance_app/features/currencies/currencies.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/formatters/money_formatter.dart';
import '../../../shared/localization/error_labels.dart';
import '../../../shared/localization/app_labels.dart';

class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balancesAsync = ref.watch(accountBalancesProvider);
    final currencies = ref.watch(currenciesProvider);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.accountsTitle)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/accounts/new'),
        child: const Icon(Icons.add),
      ),
      body: balancesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) =>
            Center(child: Text(localizedError(error, l10n))),
        data: (balances) {
          if (balances.isEmpty) {
            return Center(child: Text(l10n.accountsEmptyMessage));
          }
          return ListView.separated(
            itemCount: balances.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final item = balances[index];
              final digits = digitsFor(currencies, item.account.currencyCode);
              return ListTile(
                title: Text(item.account.name),
                subtitle: Text(l10n.accountType(item.account.type)),
                trailing: Text(
                  formatMinor(
                    item.balanceMinor,
                    item.account.currencyCode,
                    digits,
                    locale: l10n.localeName,
                  ),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                onTap: () => context.go('/accounts/${item.account.id}'),
              );
            },
          );
        },
      ),
    );
  }
}
