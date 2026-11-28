import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/transaction_kind.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';

/// Bottom Sheet глобального действия «+».
Future<TransactionKind?> showAddTransactionSheet(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showAppBottomSheet<TransactionKind>(
    context,
    builder: (sheetContext) => AppBottomSheet(
      title: l10n.addSheetTitle,
      subtitle: l10n.addSheetSubtitle,
      child: Column(
        children: [
          _ActionTile(
            kind: TransactionKind.income,
            title: l10n.transactionKindIncome,
            subtitle: l10n.addSheetIncomeSubtitle,
            icon: Icons.arrow_downward_rounded,
            accent: sheetContext.appColors.income,
          ),
          const SizedBox(height: AppSpacing.sm),
          _ActionTile(
            kind: TransactionKind.expense,
            title: l10n.transactionKindExpense,
            subtitle: l10n.addSheetExpenseSubtitle,
            icon: Icons.arrow_upward_rounded,
            accent: sheetContext.appColors.expense,
          ),
          const SizedBox(height: AppSpacing.sm),
          _ActionTile(
            kind: TransactionKind.transfer,
            title: l10n.transactionKindTransfer,
            subtitle: l10n.addSheetTransferSubtitle,
            icon: Icons.swap_horiz_rounded,
            accent: sheetContext.appColors.primary,
          ),
        ],
      ),
    ),
  );
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
  });

  final TransactionKind kind;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return AppCard(
      padding: const EdgeInsets.all(12),
      radius: AppRadii.medium,
      shadows: const [],
      onTap: () => Navigator.of(context).pop(kind),
      child: Row(
        children: [
          AppIconContainer(icon: icon, color: accent, size: 44, iconSize: 22),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.cardTitle.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTypography.caption.copyWith(
                    color: colors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            size: 20,
            color: colors.textTertiary,
          ),
        ],
      ),
    );
  }
}
