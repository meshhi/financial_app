import 'package:finance_app/features/accounts/accounts.dart';
import 'package:finance_app/features/currencies/currencies.dart';
import 'package:finance_app/features/transactions/transactions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/transaction_kind.dart';
import '../../../shared/formatters/money_formatter.dart';

class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(transactionsProvider);
    final currencies = ref.watch(currenciesProvider);
    final accounts = ref.watch(accountBalancesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Операции')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/transactions/new?kind=expense'),
        child: const Icon(Icons.add),
      ),
      body: transactions.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Ошибка: $error')),
        data: (records) {
          if (records.isEmpty) {
            return const Center(child: Text('Операций пока нет'));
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
                    );
              final accountName = posting == null
                  ? ''
                  : accountNames[posting.accountId] ?? '';
              return ListTile(
                title: Text(record.kind.label),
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
