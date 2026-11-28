import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/account_role.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/formatters/money_formatter.dart';
import '../../../../shared/localization/app_labels.dart';
import '../../../accounts/accounts.dart';
import '../../../currencies/currencies.dart';

class ActiveAccountsSection extends StatelessWidget {
  const ActiveAccountsSection({
    super.key,
    required this.balances,
    required this.currencies,
    required this.expanded,
    required this.onToggle,
    required this.onRetry,
    required this.onAddAccount,
    required this.onOpenAccount,
    required this.onShowAll,
  });

  final AsyncValue<List<AccountBalance>> balances;
  final AsyncValue<List<Currency>> currencies;
  final bool expanded;
  final VoidCallback onToggle;
  final VoidCallback onRetry;
  final VoidCallback onAddAccount;
  final ValueChanged<AccountBalance> onOpenAccount;
  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ExpandableAccountSection(
      title: l10n.homeActiveAccountsTitle,
      expanded: expanded,
      onToggle: onToggle,
      expandedKey: const Key('active-accounts-content'),
      child: balances.when(
        skipLoadingOnRefresh: true,
        skipLoadingOnReload: true,
        loading: () => const _AccountsSkeleton(),
        error: (error, stack) => AppInlineError(
          message: l10n.homeAccountsError,
          details: l10n.homeAccountsErrorDetails,
          onRetry: onRetry,
          compact: true,
        ),
        data: (items) {
          if (items.isEmpty) {
            return AppEmptyState(
              icon: Icons.account_balance_wallet_rounded,
              title: l10n.homeAccountsEmptyTitle,
              message: l10n.homeAccountsEmptyMessage,
              actionLabel: l10n.homeAddAccountAction,
              onAction: onAddAccount,
              compact: true,
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var index = 0; index < items.length; index++) ...[
                if (index > 0) const SizedBox(height: AppSpacing.sm),
                _accountCard(context, items[index]),
              ],
              const SizedBox(height: AppSpacing.xs),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: onShowAll,
                  child: Text(l10n.homeAllAccountsAction),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _accountCard(BuildContext context, AccountBalance item) {
    final account = item.account;
    final l10n = AppLocalizations.of(context);
    final digits = digitsFor(currencies, account.currencyCode);
    return AccountCard(
      title: account.name,
      subtitle: l10n.accountTypeCurrencySubtitle(
        l10n.accountType(account.type),
        account.currencyCode,
      ),
      icon: _iconFor(account.type),
      accentColor: _colorFor(context, account.type),
      amount: formatMinor(
        item.balanceMinor,
        account.currencyCode,
        digits,
        locale: l10n.localeName,
      ),
      onTap: () => onOpenAccount(item),
    );
  }

  IconData _iconFor(AccountType type) => switch (type) {
    AccountType.cash => Icons.payments_rounded,
    AccountType.bank => Icons.account_balance_rounded,
    AccountType.savings => Icons.savings_rounded,
    AccountType.creditCard => Icons.credit_card_rounded,
    AccountType.debtOwedByMe => Icons.receipt_long_rounded,
    AccountType.debtOwedToMe => Icons.handshake_rounded,
    AccountType.other => Icons.account_balance_wallet_rounded,
  };

  Color _colorFor(BuildContext context, AccountType type) {
    final colors = context.appColors;
    return switch (type) {
      AccountType.savings => colors.income,
      AccountType.creditCard || AccountType.debtOwedByMe => colors.expense,
      AccountType.cash => colors.blue,
      AccountType.debtOwedToMe => colors.orange,
      _ => colors.primary,
    };
  }
}

class _AccountsSkeleton extends StatelessWidget {
  const _AccountsSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('home-accounts-skeleton'),
      children: List.generate(
        2,
        (index) => Padding(
          padding: EdgeInsets.only(bottom: index == 0 ? AppSpacing.sm : 0),
          child: const AppCard(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            radius: AppRadii.medium,
            shadows: [],
            child: Row(
              children: [
                AppSkeleton(width: 40, height: 40, radius: 12),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppSkeleton(width: 110, height: 13, radius: 6),
                      SizedBox(height: 6),
                      AppSkeleton(width: 70, height: 10, radius: 5),
                    ],
                  ),
                ),
                AppSkeleton(width: 70, height: 14, radius: 6),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
