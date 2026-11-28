import 'package:finance_app/features/accounts/accounts.dart';
import 'package:finance_app/features/currencies/currencies.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../core/domain/recurring.dart';
import '../../../core/domain/transaction_kind.dart';
import '../../../core/services/id_generator.dart';
import '../../../shared/formatters/money_formatter.dart';
import '../../../shared/localization/error_labels.dart';
import '../../../shared/localization/app_labels.dart';
import '../domain/recurring_rule.dart';
import 'recurring_controller.dart';

class RecurringScreen extends ConsumerWidget {
  const RecurringScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final rules = ref.watch(recurringRulesProvider);
    final currencies = ref.watch(currenciesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.recurringTitle),
        actions: [
          IconButton(
            tooltip: l10n.recurringMaterializeTooltip,
            onPressed: () async {
              final created = await ref
                  .read(recurringServiceProvider)
                  .materializeDue();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(l10n.recurringCreatedSnackbar(created)),
                  ),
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
        error: (error, stack) =>
            Center(child: Text(localizedError(error, l10n))),
        data: (items) {
          if (items.isEmpty) {
            return Center(child: Text(l10n.recurringEmpty));
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final rule = items[index];
              final digits = digitsFor(currencies, rule.currencyCode);
              final nextRunDate = DateFormat.yMMMd(l10n.localeName)
                  .format(rule.nextRunAt);
              return ListTile(
                title: Text(
                  l10n.recurringRuleTitlePattern(
                    l10n.transactionKind(rule.kind),
                    formatMinor(
                      rule.amountMinor,
                      rule.currencyCode,
                      digits,
                      locale: l10n.localeName,
                    ),
                  ),
                ),
                subtitle: Text(
                  rule.intervalUnit == RecurringIntervalUnit.day
                      ? l10n.recurringNextDay(rule.intervalCount, nextRunDate)
                      : l10n.recurringNextMonth(
                          rule.intervalCount,
                          nextRunDate,
                        ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _showAddDialog(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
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
        title: Text(l10n.recurringNewRuleTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.recurringAmountLabel(currency),
                ),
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
                decoration: InputDecoration(
                  labelText: l10n.recurringIntervalLabel,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButton<TransactionKind>(
                value: kind,
                items: [
                  DropdownMenuItem(
                    value: TransactionKind.income,
                    child: Text(l10n.transactionKind(TransactionKind.income)),
                  ),
                  DropdownMenuItem(
                    value: TransactionKind.expense,
                    child: Text(l10n.transactionKind(TransactionKind.expense)),
                  ),
                ],
                onChanged: (value) => kind = value ?? kind,
              ),
              DropdownButton<RecurringIntervalUnit>(
                value: unit,
                items: [
                  DropdownMenuItem(
                    value: RecurringIntervalUnit.day,
                    child: Text(l10n.recurringUnit(RecurringIntervalUnit.day)),
                  ),
                  DropdownMenuItem(
                    value: RecurringIntervalUnit.month,
                    child: Text(
                      l10n.recurringUnit(RecurringIntervalUnit.month),
                    ),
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
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
    if (result != true || !context.mounted || accountId == null) return;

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
