import 'package:finance_app/features/accounts/accounts.dart';
import 'package:finance_app/features/currencies/currencies.dart';
import 'package:finance_app/features/transactions/transactions.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/posting_effect.dart';
import '../../../shared/formatters/money_formatter.dart';
import '../../../shared/localization/error_labels.dart';
import '../../../shared/localization/app_labels.dart';

class AccountDetailsScreen extends ConsumerWidget {
  const AccountDetailsScreen({super.key, required this.accountId});

  final String accountId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balances = ref.watch(accountBalancesProvider);
    final transactions = ref.watch(transactionsProvider);
    final currencies = ref.watch(currenciesProvider);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.accountDetailsTitle),
        actions: [
          IconButton(
            onPressed: () => context.go('/accounts/$accountId/edit'),
            icon: const Icon(Icons.edit),
          ),
        ],
      ),
      body: balances.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) =>
            Center(child: Text(localizedError(error, l10n))),
        data: (items) {
          final item = items
              .where((element) => element.account.id == accountId)
              .firstOrNull;
          if (item == null) {
            return Center(child: Text(l10n.accountNotFound));
          }
          final digits = digitsFor(currencies, item.account.currencyCode);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.account.name,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      Text(l10n.accountType(item.account.type)),
                      const SizedBox(height: 16),
                      Text(
                        formatMinor(
                          item.balanceMinor,
                          item.account.currencyCode,
                          digits,
                          locale: l10n.localeName,
                        ),
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.transactionsTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              transactions.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Text(localizedError(error, l10n)),
                data: (records) {
                  final related = records.where(
                    (record) => record.postings.any(
                      (posting) => posting.accountId == accountId,
                    ),
                  );
                  if (related.isEmpty) {
                    return Text(l10n.transactionsEmpty);
                  }
                  return Column(
                    children: related.map((record) {
                      final posting = record.postings.firstWhere(
                        (p) => p.accountId == accountId,
                      );
                      final sign = posting.effect == PostingEffect.increase
                          ? '+'
                          : '-';
                      return ListTile(
                        title: Text(l10n.transactionKind(record.kind)),
                        subtitle: Text(record.note ?? ''),
                        trailing: Text(
                          '$sign${formatMinor(posting.amountMinor, posting.currencyCode, digits, locale: l10n.localeName)}',
                        ),
                        onTap: () =>
                            context.go('/transactions/${record.id}/edit'),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
