import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';
import 'app_card.dart';
import 'app_icon_container.dart';
import 'app_skeleton.dart';

/// Строка счета в секции Active Accounts.
class AccountCard extends StatelessWidget {
  const AccountCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    this.amount,
    this.isLoading = false,
    this.onTap,
  });

  final String title;
  final String subtitle;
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
      radius: AppRadii.medium,
      onTap: onTap,
      shadows: const [],
      child: Row(
        children: [
          AppIconContainer(
            icon: icon,
            color: accentColor,
            size: 40,
            iconSize: 20,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.cardTitle.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: colors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          if (isLoading)
            const AppSkeleton(width: 80, height: 16, radius: 6)
          else
            Flexible(
              child: Text(
                amount ?? l10n.commonEmptyValue,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: AppTypography.amount.copyWith(color: colors.textPrimary),
              ),
            ),
        ],
      ),
    );
  }
}
