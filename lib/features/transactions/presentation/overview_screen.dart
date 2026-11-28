import 'package:finance_app/features/accounts/accounts.dart';
import 'package:finance_app/features/currencies/currencies.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/formatters/money_formatter.dart';

class OverviewScreen extends ConsumerWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balances = ref.watch(accountBalancesProvider);
    final currencies = ref.watch(currenciesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Обзор')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/transactions/new?kind=expense'),
        child: const Icon(Icons.add),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Быстрые действия',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              FilledButton(
                onPressed: () => context.go('/transactions/new?kind=income'),
                child: const Text('Доход'),
              ),
              FilledButton(
                onPressed: () => context.go('/transactions/new?kind=expense'),
                child: const Text('Расход'),
              ),
              OutlinedButton(
                onPressed: () => context.go('/transactions/new?kind=transfer'),
                child: const Text('Перевод'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Остатки по валютам',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          balances.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Text('Ошибка: $error'),
            data: (items) {
              if (items.isEmpty) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Добавьте счет, чтобы увидеть финансовую картину',
                    ),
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
                        formatMinor(entry.value, entry.key, digits),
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
