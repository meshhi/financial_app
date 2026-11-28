import 'package:finance_app/features/categories/categories.dart';
import 'package:finance_app/features/currencies/currencies.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../core/services/id_generator.dart';
import '../../../shared/formatters/money_formatter.dart';
import '../domain/budget.dart';
import 'budgets_controller.dart';

class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(currentMonthProvider);
    final budgets = ref.watch(budgetsProvider(month));
    final currencies = ref.watch(currenciesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Бюджеты')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context, ref, month),
        child: const Icon(Icons.add),
      ),
      body: budgets.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Ошибка: $error')),
        data: (items) {
          if (items.isEmpty) {
            return Center(child: Text('Бюджетов на $month нет'));
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final summary = ref.watch(budgetSummaryProvider(items[index].id));
              final digits = digitsFor(currencies, items[index].currencyCode);
              return ListTile(
                title: Text(
                  items[index].categoryId == null
                      ? 'Все расходы'
                      : items[index].categoryId!,
                ),
                subtitle: summary.when(
                  loading: () => const Text('Расчет...'),
                  error: (error, stack) => Text('Ошибка: $error'),
                  data: (data) => Text(
                    'Потрачено ${formatMinor(data.spentMinor, data.budget.currencyCode, digits)} '
                    'из ${formatMinor(data.budget.amountMinor, data.budget.currencyCode, digits)}',
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _showAddDialog(
    BuildContext context,
    WidgetRef ref,
    String month,
  ) async {
    final amountController = TextEditingController(text: '0');
    String? categoryId;
    final categories = ref.read(categoriesProvider).value ?? const [];
    final settings = ref.read(settingsProvider).value;
    final currency = settings?.defaultCurrency ?? 'RUB';
    final digits = digitsFor(ref.read(currenciesProvider), currency);

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Новый бюджет'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'Лимит, $currency'),
            ),
            const SizedBox(height: 8),
            DropdownButton<String?>(
              value: categoryId,
              hint: const Text('Все расходы'),
              isExpanded: true,
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('Все расходы'),
                ),
                ...categories
                    .where((category) => category.kind.name == 'expense')
                    .map(
                      (category) => DropdownMenuItem<String?>(
                        value: category.id,
                        child: Text(category.name),
                      ),
                    ),
              ],
              onChanged: (value) => categoryId = value,
            ),
          ],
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
    if (result != true || !context.mounted) return;
    final amount = parseAmount(amountController.text, digits);
    final now = DateTime.now().toUtc();
    await ref
        .read(budgetRepositoryProvider)
        .upsert(
          Budget(
            id: const IdGenerator().next(),
            spaceId: settings?.activeSpaceId ?? '',
            categoryId: categoryId,
            periodMonth: month,
            amountMinor: amount,
            currencyCode: currency,
            createdAt: now,
            updatedAt: now,
          ),
        );
  }
}
