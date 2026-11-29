import 'package:finance_app/app/navigation/back_navigation.dart';
import 'package:finance_app/design_system/design_system.dart';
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
import '../../../shared/localization/app_labels.dart';
import '../../../shared/localization/error_labels.dart';
import '../../../shared/ui/sheet_text_field.dart';
import '../../../shared/ui/user_feedback.dart';
import '../domain/recurring_rule.dart';
import 'recurring_controller.dart';

class RecurringScreen extends ConsumerWidget {
  const RecurringScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final rules = ref.watch(recurringRulesProvider);
    final currencies = ref.watch(currenciesProvider);
    // Счета нужны шторке добавления правила; заранее инициализируем провайдер,
    // иначе первое чтение в шторке вернёт AsyncLoading без данных.
    ref.watch(accountBalancesProvider);

    return AppScaffold(
      appBar: AppBar(
        leading: navigationBackLeading(context),
        title: Text(l10n.recurringTitle),
        actions: [
          AppIconButton(
            icon: Icons.sync_rounded,
            tooltip: l10n.recurringMaterializeTooltip,
            onPressed: () async {
              try {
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
              } catch (error) {
                if (context.mounted) showLocalizedError(context, error, l10n);
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingAddButton(
        onPressed: () => _showAddSheet(context, ref),
      ),
      body: rules.when(
        loading: () => const AppConstrainedListView(
          children: [_RuleSkeleton(), _RuleSkeleton()],
        ),
        error: (error, stack) => AppConstrainedListView(
          children: [
            AppInlineError(
              message: l10n.recurringLoadError,
              details: localizedError(error, l10n),
              onRetry: () => ref.invalidate(recurringRulesProvider),
            ),
          ],
        ),
        data: (items) => AppConstrainedListView(
          children: [
            if (items.isEmpty)
              AppEmptyState(
                icon: Icons.event_repeat_outlined,
                title: l10n.recurringEmpty,
                message: l10n.homeYourMoneyInfo,
                actionLabel: l10n.commonAdd,
                onAction: () => _showAddSheet(context, ref),
              )
            else
              for (final rule in items) ...[
                _ruleRow(context, rule, currencies, l10n),
                const SizedBox(height: AppSpacing.xs),
              ],
          ],
        ),
      ),
    );
  }

  Widget _ruleRow(
    BuildContext context,
    RecurringRule rule,
    AsyncValue<List<Currency>> currencies,
    AppLocalizations l10n,
  ) {
    final nextRunDate = DateFormat.yMMMd(l10n.localeName)
        .format(rule.nextRunAt);
    return AppListRow(
      icon: rule.kind == TransactionKind.income
          ? Icons.south_west_rounded
          : Icons.north_east_rounded,
      accentColor: rule.kind == TransactionKind.income
          ? context.appColors.income
          : context.appColors.expense,
      title: l10n.recurringRuleTitlePattern(
        l10n.transactionKind(rule.kind),
        formatMinor(
          rule.amountMinor,
          rule.currencyCode,
          digitsFor(currencies, rule.currencyCode),
          locale: l10n.localeName,
        ),
      ),
      subtitle: rule.intervalUnit == RecurringIntervalUnit.day
          ? l10n.recurringNextDay(rule.intervalCount, nextRunDate)
          : l10n.recurringNextMonth(rule.intervalCount, nextRunDate),
    );
  }

  Future<void> _showAddSheet(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final amountController = TextEditingController(text: '0');
    final intervalController = TextEditingController(text: '1');
    var kind = TransactionKind.expense;
    var unit = RecurringIntervalUnit.month;
    final accounts = ref.read(accountBalancesProvider).value ?? const [];
    final settings = await ref.read(settingsProvider.future);
    String? accountId = accounts.firstOrNull?.account.id;
    final currency = settings.defaultCurrency;
    final currencies = ref.read(currenciesProvider);
    final digits = digitsFor(currencies, currency);
    if (!context.mounted) return;

    final result = await showAppBottomSheet<bool>(
      context,
      builder: (_) => StatefulBuilder(
        builder: (context, setSheetState) => AppBottomSheet(
          title: l10n.recurringNewRuleTitle,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SheetTextField(
                controller: amountController,
                label: l10n.recurringAmountLabel(currency),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: AppSpacing.md),
              AppSegmentedControl<TransactionKind>(
                options: [
                  AppSegmentedOption(
                    value: TransactionKind.expense,
                    label: l10n.transactionKindExpense,
                  ),
                  AppSegmentedOption(
                    value: TransactionKind.income,
                    label: l10n.transactionKindIncome,
                  ),
                ],
                selected: kind,
                onChanged: (value) => setSheetState(() => kind = value),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: accountId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.accountLabel,
                  border: const OutlineInputBorder(
                    borderRadius: appControlRadius,
                  ),
                ),
                items: accounts
                    .map(
                      (item) => DropdownMenuItem<String>(
                        value: item.account.id,
                        child: Text(item.account.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setSheetState(() => accountId = value),
              ),
              const SizedBox(height: AppSpacing.md),
              SheetTextField(
                controller: intervalController,
                label: l10n.recurringIntervalLabel,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: AppSpacing.md),
              AppSegmentedControl<RecurringIntervalUnit>(
                options: [
                  AppSegmentedOption(
                    value: RecurringIntervalUnit.day,
                    label: l10n.recurringUnit(RecurringIntervalUnit.day),
                  ),
                  AppSegmentedOption(
                    value: RecurringIntervalUnit.month,
                    label: l10n.recurringUnit(RecurringIntervalUnit.month),
                  ),
                ],
                selected: unit,
                onChanged: (value) => setSheetState(() => unit = value),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppPrimaryButton(
                label: l10n.commonSave,
                icon: Icons.save_rounded,
                expanded: true,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ],
          ),
        ),
      ),
    );
    if (result != true || !context.mounted) return;
    if (accountId == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.accountsEmptyMessage)));
      return;
    }

    late final BigInt amount;
    try {
      amount = parseAmount(
        amountController.text,
        digits,
        locale: l10n.localeName,
      );
    } on AmountParseException catch (error) {
      showLocalizedError(context, error, l10n);
      return;
    }
    final interval = int.tryParse(intervalController.text) ?? 1;
    if (amount <= BigInt.zero) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.errorAmountPositive)));
      return;
    }

    final spaceId = await activeSpaceIdOrError(context, ref, l10n);
    if (spaceId == null) return;

    final now = DateTime.now().toUtc();
    try {
      await ref
          .read(recurringRepositoryProvider)
          .upsert(
            RecurringRule(
              id: const IdGenerator().next(),
              spaceId: spaceId,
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
    } catch (error) {
      if (context.mounted) showLocalizedError(context, error, l10n);
    }
  }
}

class _RuleSkeleton extends StatelessWidget {
  const _RuleSkeleton();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: const [
          AppSkeleton(width: 40, height: 40, radius: AppRadii.small),
          SizedBox(width: AppSpacing.md),
          Expanded(child: AppSkeleton(height: 14)),
        ],
      ),
    );
  }
}
