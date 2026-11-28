import 'package:finance_app/features/accounts/accounts.dart';
import 'package:finance_app/features/currencies/currencies.dart';
import 'package:finance_app/features/transactions/transactions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/account_role.dart';
import '../../../core/domain/posting_effect.dart';
import '../../../core/domain/transaction_kind.dart';
import '../../../shared/formatters/money_formatter.dart';

class AccountDetailsScreen extends ConsumerWidget {
  const AccountDetailsScreen({super.key, required this.accountId});

  final String accountId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balances = ref.watch(accountBalancesProvider);
    final transactions = ref.watch(transactionsProvider);
    final currencies = ref.watch(currenciesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Детали счета'),
        actions: [
          IconButton(
            onPressed: () => context.go('/accounts/$accountId/edit'),
            icon: const Icon(Icons.edit),
          ),
        ],
      ),
      body: balances.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Ошибка: $error')),
        data: (items) {
          final item = items
              .where((element) => element.account.id == accountId)
              .firstOrNull;
          if (item == null) {
            return const Center(child: Text('Счет не найден'));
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
                      Text(item.account.type.label),
                      const SizedBox(height: 16),
                      Text(
                        formatMinor(
                          item.balanceMinor,
                          item.account.currencyCode,
                          digits,
                        ),
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('Операции', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              transactions.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Text('Ошибка: $error'),
                data: (records) {
                  final related = records.where(
                    (record) => record.postings.any(
                      (posting) => posting.accountId == accountId,
                    ),
                  );
                  if (related.isEmpty) {
                    return const Text('Операций пока нет');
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
                        title: Text(record.kind.label),
                        subtitle: Text(record.note ?? ''),
                        trailing: Text(
                          '$sign${formatMinor(posting.amountMinor, posting.currencyCode, digits)}',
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
