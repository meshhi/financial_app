import 'package:finance_app/app/navigation/back_navigation.dart';
import 'package:finance_app/design_system/design_system.dart';
import 'package:finance_app/features/accounts/accounts.dart';
import 'package:finance_app/features/currencies/currencies.dart';
import 'package:finance_app/features/transactions/transactions.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/transaction_kind.dart';
import '../../../shared/formatters/money_formatter.dart';
import '../../../shared/localization/app_labels.dart';
import '../../../shared/localization/error_labels.dart';

class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(transactionsProvider);
    final currencies = ref.watch(currenciesProvider);
    final accounts = ref.watch(accountBalancesProvider);
    final l10n = AppLocalizations.of(context);

    void openNew() => context.push('/transactions/new?kind=expense');

    return AppScaffold(
      appBar: AppBar(
        leading: navigationBackLeading(context),
        title: Text(l10n.transactionsTitle),
      ),
      floatingActionButton: FloatingAddButton(onPressed: openNew),
      body: transactions.when(
        loading: () => const AppConstrainedListView(
          children: [_TransactionSkeleton(), _TransactionSkeleton()],
        ),
        error: (error, stack) => AppConstrainedListView(
          children: [
            AppInlineError(
              message: l10n.transactionsLoadError,
              details: localizedError(error, l10n),
              onRetry: () => ref.invalidate(transactionsProvider),
            ),
          ],
        ),
        data: (records) => AppConstrainedListView(
          children: [
            if (records.isEmpty)
              AppEmptyState(
                icon: Icons.receipt_long_outlined,
                title: l10n.transactionsEmpty,
                message: l10n.homeTransactionsEmptyMessage,
                actionLabel: l10n.commonAddTransaction,
                onAction: openNew,
              )
            else
              for (final record in records) ...[
                _transactionTile(
                  context,
                  record,
                  accounts.value ?? const [],
                  currencies,
                  l10n,
                ),
                const SizedBox(height: AppSpacing.xs),
              ],
          ],
        ),
      ),
    );
  }

  Widget _transactionTile(
    BuildContext context,
    TransactionRecord record,
    List<AccountBalance> accounts,
    AsyncValue<List<Currency>> currencies,
    AppLocalizations l10n,
  ) {
    final colors = context.appColors;
    final posting = record.postings.firstOrNull;
    final kind = record.kind;
    final digits = posting == null
        ? 2
        : digitsFor(currencies, posting.currencyCode);
    final amount = posting == null
        ? l10n.commonEmptyValue
        : '${_prefixFor(kind)}${formatMinor(posting.amountMinor, posting.currencyCode, digits, locale: l10n.localeName)}';
    final accountNames = {
      for (final item in accounts) item.account.id: item.account.name,
    };
    final subtitleParts = <String>[
      if (posting != null) accountNames[posting.accountId] ?? '',
      record.note ?? '',
    ].where((value) => value.isNotEmpty).toList();

    return TransactionListItem(
      title: l10n.transactionKind(kind),
      subtitle: subtitleParts.join(' · '),
      icon: switch (kind) {
        TransactionKind.income => Icons.south_west_rounded,
        TransactionKind.expense => Icons.north_east_rounded,
        TransactionKind.transfer => Icons.swap_horiz_rounded,
      },
      accentColor: switch (kind) {
        TransactionKind.income => colors.income,
        TransactionKind.expense => colors.expense,
        TransactionKind.transfer => colors.primary,
      },
      amount: amount,
      amountColor: switch (kind) {
        TransactionKind.income => colors.incomeText,
        TransactionKind.expense => colors.expenseText,
        TransactionKind.transfer => colors.textSecondary,
      },
      onTap: () => context.push('/transactions/${record.id}/edit'),
    );
  }

  String _prefixFor(TransactionKind kind) => switch (kind) {
    TransactionKind.income => '+',
    TransactionKind.expense => '−',
    TransactionKind.transfer => '',
  };
}

class _TransactionSkeleton extends StatelessWidget {
  const _TransactionSkeleton();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: const [
          AppSkeleton(width: 40, height: 40, radius: AppRadii.small),
          SizedBox(width: AppSpacing.md),
          Expanded(child: AppSkeleton(height: 14)),
          SizedBox(width: AppSpacing.md),
          AppSkeleton(width: 80, height: 14),
        ],
      ),
    );
  }
}
