import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/transaction_kind.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/formatters/money_formatter.dart';
import '../../domain/home_period.dart';
import '../../domain/home_transaction_item.dart';
import '../date_labels.dart';

class TransactionsSection extends StatelessWidget {
  const TransactionsSection({
    super.key,
    required this.items,
    required this.period,
    required this.now,
    required this.onPeriodSelected,
    required this.onRetry,
    required this.onShowAll,
    required this.onOpen,
    required this.onAdd,
  });

  final AsyncValue<List<HomeTransactionItem>> items;
  final HomePeriod period;
  final DateTime now;
  final ValueChanged<HomePeriod> onPeriodSelected;
  final VoidCallback onRetry;
  final VoidCallback onShowAll;
  final ValueChanged<HomeTransactionItem> onOpen;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(
          title: l10n.homeTransactionsTitle,
          trailing: AppPeriodSelector<HomePeriod>(
            label: period.label(now, locale: l10n.localeName),
            selected: period,
            options: HomePeriod.values
                .map(
                  (value) => AppPeriodOption(
                    value: value,
                    label: value.label(now, locale: l10n.localeName),
                  ),
                )
                .toList(),
            onSelected: onPeriodSelected,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        items.when(
          skipLoadingOnRefresh: true,
          skipLoadingOnReload: true,
          loading: () => const _TransactionsSkeleton(),
          error: (error, stack) => AppInlineError(
            message: l10n.homeTransactionsError,
            details: l10n.homeTransactionsErrorDetails,
            onRetry: onRetry,
          ),
          data: (records) {
            if (records.isEmpty) {
              return AppEmptyState(
                icon: Icons.receipt_long_rounded,
                title: l10n.transactionsEmpty,
                message: l10n.homeTransactionsEmptyMessage,
                actionLabel: l10n.homeAddTransactionAction,
                onAction: onAdd,
                compact: true,
              );
            }
            return _TransactionsList(
              items: records,
              now: now,
              onOpen: onOpen,
              onShowAll: onShowAll,
            );
          },
        ),
      ],
    );
  }
}

class _TransactionsList extends StatelessWidget {
  const _TransactionsList({
    required this.items,
    required this.now,
    required this.onOpen,
    required this.onShowAll,
  });

  final List<HomeTransactionItem> items;
  final DateTime now;
  final ValueChanged<HomeTransactionItem> onOpen;
  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final visible = items.take(8).toList();
    final groups = <DateTime, List<HomeTransactionItem>>{};
    for (final item in visible) {
      final day = DateTime(
        item.occurredAt.year,
        item.occurredAt.month,
        item.occurredAt.day,
      );
      groups.putIfAbsent(day, () => []).add(item);
    }

    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final entry in groups.entries) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  formatDayLabel(entry.key, now, l10n),
                  style: AppTypography.caption.copyWith(
                    color: colors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ),
              if (_dayTotal(entry.value, l10n) != null)
                Text(
                  _dayTotal(entry.value, l10n)!,
                  style: AppTypography.caption.copyWith(
                    color: colors.textSecondary,
                    fontSize: 11,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          for (var index = 0; index < entry.value.length; index++) ...[
            if (index > 0) const SizedBox(height: AppSpacing.sm),
            _transaction(context, entry.value[index]),
          ],
          const SizedBox(height: AppSpacing.lg),
        ],
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: onShowAll,
            child: Text(l10n.homeAllTransactionsAction),
          ),
        ),
      ],
    );
  }

  Widget _transaction(BuildContext context, HomeTransactionItem item) {
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context);
    final (prefix, color) = switch (item.kind) {
      TransactionKind.income => ('+', colors.incomeText),
      TransactionKind.expense => ('−', colors.expenseText),
      TransactionKind.transfer => ('', colors.textSecondary),
    };
    final amount =
        '$prefix${formatMinor(item.amountMinor, item.currencyCode, item.decimalDigits, locale: l10n.localeName)}';
    return TransactionListItem(
      title: item.title,
      subtitle: item.subtitle,
      icon: _iconFor(item),
      accentColor: _accentFor(context, item),
      amount: amount,
      amountColor: color,
      onTap: () => onOpen(item),
    );
  }

  IconData _iconFor(HomeTransactionItem item) {
    final title = item.title.toLowerCase();
    if (title.contains('кафе') ||
        title.contains('ресторан') ||
        title.contains('cafe') ||
        title.contains('restaurant')) {
      return Icons.restaurant_rounded;
    }
    return switch (item.kind) {
      TransactionKind.income => Icons.south_west_rounded,
      TransactionKind.expense => Icons.north_east_rounded,
      TransactionKind.transfer => Icons.swap_horiz_rounded,
    };
  }

  Color _accentFor(BuildContext context, HomeTransactionItem item) {
    final colors = context.appColors;
    return switch (item.kind) {
      TransactionKind.income => colors.income,
      TransactionKind.expense => colors.expense,
      TransactionKind.transfer => colors.primary,
    };
  }

  String? _dayTotal(List<HomeTransactionItem> dayItems, AppLocalizations l10n) {
    final currencies = dayItems.map((item) => item.currencyCode).toSet();
    if (currencies.length != 1) return null;

    var net = BigInt.zero;
    for (final item in dayItems) {
      switch (item.kind) {
        case TransactionKind.income:
          net += item.amountMinor;
        case TransactionKind.expense:
          net -= item.amountMinor;
        case TransactionKind.transfer:
          break;
      }
    }
    final prefix = net.isNegative
        ? '−'
        : net > BigInt.zero
        ? '+'
        : '';
    return '$prefix${formatMinor(net.abs(), currencies.first, dayItems.first.decimalDigits, locale: l10n.localeName)}';
  }
}

class _TransactionsSkeleton extends StatelessWidget {
  const _TransactionsSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('home-transactions-skeleton'),
      children: List.generate(
        3,
        (index) => Padding(
          padding: EdgeInsets.only(bottom: index == 2 ? 0 : AppSpacing.sm),
          child: const AppCard(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
                      AppSkeleton(width: 120, height: 13, radius: 6),
                      SizedBox(height: 6),
                      AppSkeleton(width: 80, height: 10, radius: 5),
                    ],
                  ),
                ),
                AppSkeleton(width: 74, height: 14, radius: 6),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
