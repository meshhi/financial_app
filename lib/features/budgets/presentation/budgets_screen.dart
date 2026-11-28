import 'package:finance_app/features/categories/categories.dart';
import 'package:finance_app/features/currencies/currencies.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../core/services/id_generator.dart';
import '../../../shared/formatters/money_formatter.dart';
import '../../../shared/localization/error_labels.dart';
import '../domain/budget.dart';
import 'budgets_controller.dart';

class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final month = ref.watch(currentMonthProvider);
    final budgets = ref.watch(budgetsProvider(month));
    final currencies = ref.watch(currenciesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.budgetsTitle)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context, ref, month),
        child: const Icon(Icons.add),
      ),
      body: budgets.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) =>
            Center(child: Text(localizedError(error, l10n))),
        data: (items) {
          if (items.isEmpty) {
            final monthLabel = DateFormat.yMMMM(l10n.localeName)
                .format(DateTime.parse('$month-01'));
            return Center(child: Text(l10n.budgetsEmptyForMonth(monthLabel)));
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
                      ? l10n.budgetAllExpenses
                      : items[index].categoryId!,
                ),
                subtitle: summary.when(
                  loading: () => Text(l10n.commonCalculating),
                  error: (error, stack) => Text(localizedError(error, l10n)),
                  data: (data) => Text(
                    l10n.budgetSpentOf(
                      formatMinor(
                        data.spentMinor,
                        data.budget.currencyCode,
                        digits,
                        locale: l10n.localeName,
                      ),
                      formatMinor(
                        data.budget.amountMinor,
                        data.budget.currencyCode,
                        digits,
                        locale: l10n.localeName,
                      ),
                    ),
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
    final l10n = AppLocalizations.of(context);
    final amountController = TextEditingController(text: '0');
    String? categoryId;
    final categories = ref.read(categoriesProvider).value ?? const [];
    final settings = ref.read(settingsProvider).value;
    final currency = settings?.defaultCurrency ?? 'RUB';
    final digits = digitsFor(ref.read(currenciesProvider), currency);

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.budgetNewTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.budgetLimitLabel(currency),
              ),
            ),
            const SizedBox(height: 8),
            DropdownButton<String?>(
              value: categoryId,
              hint: Text(l10n.budgetAllExpenses),
              isExpanded: true,
              items: [
                DropdownMenuItem<String?>(
                  value: null,
                  child: Text(l10n.budgetAllExpenses),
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
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
    if (result != true || !context.mounted) return;

    late final BigInt amount;
    try {
      amount = parseAmount(
        amountController.text,
        digits,
        locale: l10n.localeName,
      );
    } on AmountParseException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message(l10n))));
      }
      return;
    }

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
