import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';
import 'app_skeleton.dart';

/// Заголовок баланса для Hero-панели.
class BalanceHeader extends StatelessWidget {
  const BalanceHeader({
    super.key,
    required this.label,
    this.amount,
    this.delta,
    this.warning,
    this.isLoading = false,
    this.error,
    this.onRetry,
    this.onDark = true,
  });

  final String label;
  final String? amount;
  final String? delta;
  final String? warning;
  final bool isLoading;
  final String? error;
  final VoidCallback? onRetry;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context);
    final primary = onDark ? colors.onPrimary : colors.textPrimary;
    final secondary = onDark
        ? colors.onPrimary.withValues(alpha: 0.72)
        : colors.textSecondary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppTypography.label.copyWith(
            color: secondary,
            fontSize: 12,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (isLoading)
          AppSkeleton(
            width: 190,
            height: 38,
            radius: 10,
            color: colors.onPrimary.withValues(alpha: 0.18),
          )
        else if (error != null)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.commonEmptyValue,
                style: AppTypography.balance.copyWith(color: primary),
              ),
              const SizedBox(width: AppSpacing.sm),
              TextButton(
                onPressed: onRetry,
                style: TextButton.styleFrom(
                  foregroundColor: primary,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 40),
                ),
                child: Text(l10n.commonRetry),
              ),
            ],
          )
        else
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              amount ?? l10n.commonEmptyValue,
              style: AppTypography.balance.copyWith(color: primary),
            ),
          ),
        if (isLoading) ...[
          const SizedBox(height: AppSpacing.sm),
          AppSkeleton(
            width: 130,
            height: 12,
            radius: 6,
            color: colors.onPrimary.withValues(alpha: 0.14),
          ),
        ] else if (error == null && delta != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.trending_up_rounded, size: 14, color: secondary),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  delta!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(color: secondary),
                ),
              ),
            ],
          ),
        ],
        if (!isLoading && error == null && warning != null) ...[
          const SizedBox(height: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.info_outline_rounded, size: 13, color: secondary),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  warning!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: secondary,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
