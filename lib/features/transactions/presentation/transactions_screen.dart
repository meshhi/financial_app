import 'package:finance_app/features/accounts/accounts.dart';
import 'package:finance_app/features/currencies/currencies.dart';
import 'package:finance_app/features/transactions/transactions.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/formatters/money_formatter.dart';
import '../../../shared/localization/error_labels.dart';
import '../../../shared/localization/app_labels.dart';

class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(transactionsProvider);
    final currencies = ref.watch(currenciesProvider);
    final accounts = ref.watch(accountBalancesProvider);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.transactionsTitle)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/transactions/new?kind=expense'),
        child: const Icon(Icons.add),
      ),
      body: transactions.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) =>
            Center(child: Text(localizedError(error, l10n))),
        data: (records) {
          if (records.isEmpty) {
            return Center(child: Text(l10n.transactionsEmpty));
          }
          final accountNames = {
            for (final item in accounts.value ?? const [])
              item.account.id: item.account.name,
          };
          return ListView.separated(
            itemCount: records.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final record = records[index];
              final posting = record.postings.firstOrNull;
              final digits = posting == null
                  ? 2
                  : digitsFor(currencies, posting.currencyCode);
              final amount = posting == null
                  ? ''
                  : formatMinor(
                      posting.amountMinor,
                      posting.currencyCode,
                      digits,
                      locale: l10n.localeName,
                    );
              final accountName = posting == null
                  ? ''
                  : accountNames[posting.accountId] ?? '';
              return ListTile(
                title: Text(l10n.transactionKind(record.kind)),
                subtitle: Text(
                  [
                    accountName,
                    record.note,
                  ].whereType<String>().where((s) => s.isNotEmpty).join(' · '),
                ),
                trailing: Text(amount),
                onTap: () => context.go('/transactions/${record.id}/edit'),
              );
            },
          );
        },
      ),
    );
  }
}
