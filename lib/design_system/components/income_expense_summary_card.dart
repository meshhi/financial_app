import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';
import 'app_card.dart';
import 'app_icon_container.dart';
import 'app_skeleton.dart';

/// Компактная карточка показателя Income / Expenses.
class IncomeExpenseSummaryCard extends StatelessWidget {
  const IncomeExpenseSummaryCard({
    super.key,
    required this.label,
    required this.icon,
    required this.accentColor,
    this.amount,
    this.isLoading = false,
    this.onTap,
  });

  final String label;
  final IconData icon;
  final Color accentColor;
  final String? amount;
  final bool isLoading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context);
    return AppCard(
      padding: const EdgeInsets.all(14),
      radius: 20,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppIconContainer(
            icon: icon,
            color: accentColor,
            size: 36,
            iconSize: 18,
          ),
          const SizedBox(height: 14),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: colors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          if (isLoading)
            const AppSkeleton(width: 92, height: 20, radius: 6)
          else
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                amount ?? l10n.commonEmptyValue,
                maxLines: 1,
                style: AppTypography.amountLarge.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
