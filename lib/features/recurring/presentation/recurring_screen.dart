import 'package:finance_app/features/accounts/accounts.dart';
import 'package:finance_app/features/currencies/currencies.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../core/domain/recurring.dart';
import '../../../core/domain/transaction_kind.dart';
import '../../../core/services/id_generator.dart';
import '../../../shared/formatters/money_formatter.dart';
import '../domain/recurring_rule.dart';
import 'recurring_controller.dart';

class RecurringScreen extends ConsumerWidget {
  const RecurringScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rules = ref.watch(recurringRulesProvider);
    final currencies = ref.watch(currenciesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Регулярные операции'),
        actions: [
          IconButton(
            tooltip: 'Создать просроченные операции',
            onPressed: () async {
              final created = await ref
                  .read(recurringServiceProvider)
                  .materializeDue();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Создано операций: $created')),
                );
              }
            },
            icon: const Icon(Icons.sync),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context, ref),
        child: const Icon(Icons.add),
      ),
      body: rules.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Ошибка: $error')),
        data: (items) {
          if (items.isEmpty) {
            return const Center(child: Text('Регулярных операций пока нет'));
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final rule = items[index];
              final digits = digitsFor(currencies, rule.currencyCode);
              return ListTile(
                title: Text(
                  '${rule.kind.label}: ${formatMinor(rule.amountMinor, rule.currencyCode, digits)}',
                ),
                subtitle: Text(
                  'Каждые ${rule.intervalCount} ${rule.intervalUnit.label}, '
                  'следующий: ${rule.nextRunAt.toIso8601String().substring(0, 10)}',
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _showAddDialog(BuildContext context, WidgetRef ref) async {
    final amountController = TextEditingController(text: '0');
    final intervalController = TextEditingController(text: '1');
    var kind = TransactionKind.expense;
    var unit = RecurringIntervalUnit.month;
    final accounts = ref.read(accountBalancesProvider).value ?? const [];
    final settings = ref.read(settingsProvider).value;
    String? accountId = accounts.firstOrNull?.account.id;
    final currency = settings?.defaultCurrency ?? 'RUB';
    final digits = digitsFor(ref.read(currenciesProvider), currency);

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Новое правило'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: 'Сумма, $currency'),
              ),
              const SizedBox(height: 8),
              DropdownButton<String?>(
                value: accountId,
                isExpanded: true,
                items: accounts
                    .map(
                      (item) => DropdownMenuItem<String?>(
                        value: item.account.id,
                        child: Text(item.account.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) => accountId = value,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: intervalController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Интервал'),
              ),
              const SizedBox(height: 8),
              DropdownButton<TransactionKind>(
                value: kind,
                items: const [
                  DropdownMenuItem(
                    value: TransactionKind.income,
                    child: Text('Доход'),
                  ),
                  DropdownMenuItem(
                    value: TransactionKind.expense,
                    child: Text('Расход'),
                  ),
                ],
                onChanged: (value) => kind = value ?? kind,
              ),
              DropdownButton<RecurringIntervalUnit>(
                value: unit,
                items: const [
                  DropdownMenuItem(
                    value: RecurringIntervalUnit.day,
                    child: Text('дней'),
                  ),
                  DropdownMenuItem(
                    value: RecurringIntervalUnit.month,
                    child: Text('месяцев'),
                  ),
                ],
                onChanged: (value) => unit = value ?? unit,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
    if (result != true || !context.mounted || accountId == null) return;

    final amount = parseAmount(amountController.text, digits);
    final interval = int.tryParse(intervalController.text) ?? 1;
    final now = DateTime.now().toUtc();
    await ref
        .read(recurringRepositoryProvider)
        .upsert(
          RecurringRule(
            id: const IdGenerator().next(),
            spaceId: settings?.activeSpaceId ?? '',
            kind: kind,
            targetAccountId: accountId!,
            amountMinor: amount,
            currencyCode: currency,
            targetCurrencyCode: currency,
            intervalCount: interval < 1 ? 1 : interval,
            intervalUnit: unit,
            nextRunAt: now,
            createdAt: now,
            updatedAt: now,
          ),
        );
  }
}
