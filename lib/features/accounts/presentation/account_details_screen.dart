import 'package:finance_app/app/navigation/back_navigation.dart';
import 'package:finance_app/design_system/design_system.dart';
import 'package:finance_app/features/accounts/accounts.dart';
import 'package:finance_app/features/currencies/currencies.dart';
import 'package:finance_app/features/transactions/transactions.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/posting_effect.dart';
import '../../../core/domain/transaction_kind.dart';
import '../../../shared/formatters/money_formatter.dart';
import '../../../shared/localization/app_labels.dart';
import '../../../shared/localization/error_labels.dart';
import '../../../shared/ui/account_presentation.dart';

class AccountDetailsScreen extends ConsumerWidget {
  const AccountDetailsScreen({super.key, required this.accountId});

  final String accountId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balances = ref.watch(accountBalancesProvider);
    final transactions = ref.watch(transactionsProvider);
    final currencies = ref.watch(currenciesProvider);
    final l10n = AppLocalizations.of(context);

    return AppScaffold(
      appBar: AppBar(
        leading: navigationBackLeading(context),
        title: Text(l10n.accountDetailsTitle),
        actions: [
          AppIconButton(
            icon: Icons.edit_outlined,
            tooltip: l10n.accountEditTitle,
            onPressed: () => context.push('/accounts/$accountId/edit'),
          ),
        ],
      ),
      body: balances.when(
        loading: () => const AppConstrainedListView(
          children: [AppCard(child: AppSkeleton(height: 14))],
        ),
        error: (error, stack) => AppConstrainedListView(
          children: [
            AppInlineError(
              message: l10n.accountsLoadError,
              details: localizedError(error, l10n),
              onRetry: () => ref.invalidate(accountBalancesProvider),
            ),
          ],
        ),
        data: (items) {
          final item = items
              .where((element) => element.account.id == accountId)
              .firstOrNull;
          if (item == null) {
            return AppConstrainedListView(
              children: [
                AppEmptyState(
                  icon: Icons.account_balance_wallet_outlined,
                  title: l10n.accountNotFound,
                  message: l10n.accountsEmptyMessage,
                ),
              ],
            );
          }

          return AppConstrainedListView(
            children: [
              AppCard(
                child: Row(
                  children: [
                    AppIconContainer(
                      icon: accountIcon(item.account.type),
                      color: accountColor(context.appColors, item.account.type),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.account.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.sectionTitle.copyWith(
                              color: context.appColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.accountType(item.account.type),
                            style: AppTypography.caption.copyWith(
                              color: context.appColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.homeCurrentBalance,
                      style: AppTypography.caption.copyWith(
                        color: context.appColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    MoneyAmount(
                      minor: item.balanceMinor,
                      currencyCode: item.account.currencyCode,
                      decimalDigits: digitsFor(
                        currencies,
                        item.account.currencyCode,
                      ),
                      locale: l10n.localeName,
                      style: AppTypography.amountLarge,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.section),
              AppSectionHeader(title: l10n.transactionsTitle),
              const SizedBox(height: AppSpacing.sm),
              ...switch (transactions) {
                AsyncError(:final error) => [
                  AppInlineError(
                    message: l10n.transactionsLoadError,
                    details: localizedError(error, l10n),
                    onRetry: () => ref.invalidate(transactionsProvider),
                  ),
                ],
                AsyncData(:final value) => _relatedTransactions(
                  context,
                  value,
                  currencies,
                  l10n,
                ),
                _ => const [AppCard(child: AppSkeleton(height: 14))],
              },
            ],
          );
        },
      ),
    );
  }

  List<Widget> _relatedTransactions(
    BuildContext context,
    List<TransactionRecord> records,
    AsyncValue<List<Currency>> currencies,
    AppLocalizations l10n,
  ) {
    final colors = context.appColors;
    final related = records
        .where(
          (record) =>
              record.postings.any((posting) => posting.accountId == accountId),
        )
        .toList();
    if (related.isEmpty) {
      return [AppCard(child: Text(l10n.transactionsEmpty))];
    }
    return [
      for (final record in related) ...[
        () {
          final posting = record.postings.firstWhere(
            (p) => p.accountId == accountId,
          );
          final sign = posting.effect == PostingEffect.increase ? '+' : '−';
          return TransactionListItem(
            title: l10n.transactionKind(record.kind),
            subtitle: record.note,
            icon: switch (record.kind) {
              TransactionKind.income => Icons.south_west_rounded,
              TransactionKind.expense => Icons.north_east_rounded,
              TransactionKind.transfer => Icons.swap_horiz_rounded,
            },
            accentColor: switch (record.kind) {
              TransactionKind.income => colors.income,
              TransactionKind.expense => colors.expense,
              TransactionKind.transfer => colors.primary,
            },
            amount:
                '$sign${formatMinor(posting.amountMinor, posting.currencyCode, digitsFor(currencies, posting.currencyCode), locale: l10n.localeName)}',
            amountColor: posting.effect == PostingEffect.increase
                ? colors.incomeText
                : colors.expenseText,
            onTap: () => context.push('/transactions/${record.id}/edit'),
          );
        }(),
        const SizedBox(height: AppSpacing.xs),
      ],
    ];
  }
}
