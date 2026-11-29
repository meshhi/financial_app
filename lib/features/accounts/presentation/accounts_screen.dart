import 'package:finance_app/app/navigation/back_navigation.dart';
import 'package:finance_app/design_system/design_system.dart';
import 'package:finance_app/features/accounts/accounts.dart';
import 'package:finance_app/features/currencies/currencies.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/formatters/money_formatter.dart';
import '../../../shared/localization/app_labels.dart';
import '../../../shared/localization/error_labels.dart';
import '../../../shared/ui/account_presentation.dart';

class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balancesAsync = ref.watch(accountBalancesProvider);
    final currencies = ref.watch(currenciesProvider);
    final l10n = AppLocalizations.of(context);

    void openNew() => context.push('/accounts/new');

    return AppScaffold(
      appBar: AppBar(
        leading: navigationBackLeading(context),
        title: Text(l10n.accountsTitle),
        actions: [
          AppIconButton(
            icon: Icons.add_rounded,
            tooltip: l10n.accountNewTitle,
            onPressed: openNew,
          ),
        ],
      ),
      body: balancesAsync.when(
        loading: () => const AppConstrainedListView(
          children: [
            _AccountSkeleton(),
            _AccountSkeleton(),
            _AccountSkeleton(),
          ],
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
        data: (balances) => AppConstrainedListView(
          children: [
            if (balances.isEmpty)
              AppEmptyState(
                icon: Icons.account_balance_wallet_outlined,
                title: l10n.homeAccountsEmptyTitle,
                message: l10n.accountsEmptyMessage,
                actionLabel: l10n.homeAddAccountAction,
                onAction: openNew,
              )
            else
              for (final item in balances) ...[
                AccountCard(
                  title: item.account.name,
                  subtitle: l10n.accountTypeCurrencySubtitle(
                    l10n.accountType(item.account.type),
                    item.account.currencyCode,
                  ),
                  icon: accountIcon(item.account.type),
                  accentColor: accountColor(
                    context.appColors,
                    item.account.type,
                  ),
                  amount: formatMinor(
                    item.balanceMinor,
                    item.account.currencyCode,
                    digitsFor(currencies, item.account.currencyCode),
                    locale: l10n.localeName,
                  ),
                  onTap: () => context.push('/accounts/${item.account.id}'),
                ),
                const SizedBox(height: AppSpacing.xs),
              ],
          ],
        ),
      ),
    );
  }
}

class _AccountSkeleton extends StatelessWidget {
  const _AccountSkeleton();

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
