import 'package:material_ui/material_ui.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

/// Заголовок секции с необязательным действием справа.
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.trailing,
    this.showInfo = false,
    this.infoText,
    this.onTap,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Widget? trailing;
  final bool showInfo;
  final String? infoText;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final titleWidget = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            title,
            style: AppTypography.sectionTitle.copyWith(
              color: colors.textPrimary,
              fontSize: 18,
            ),
          ),
        ),
        if (showInfo) ...[
          const SizedBox(width: AppSpacing.xs),
          Tooltip(
            message: infoText ?? title,
            child: Icon(
              Icons.info_outline_rounded,
              size: 16,
              color: colors.textTertiary,
            ),
          ),
        ],
      ],
    );

    final row = Row(
      children: [
        Expanded(child: titleWidget),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              minimumSize: const Size(0, 40),
              foregroundColor: colors.textSecondary,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(actionLabel!),
                const SizedBox(width: 2),
                const Icon(Icons.chevron_right_rounded, size: 18),
              ],
            ),
          ),
        ?trailing,
      ],
    );

    if (onTap == null) return row;

    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.smallBorder,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: row,
        ),
      ),
    );
  }
}
