import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

class AppPeriodOption<T> {
  const AppPeriodOption({required this.value, required this.label});

  final T value;
  final String label;
}

/// Pill-селектор периода. Используется в Hero и заголовке операций.
class AppPeriodSelector<T> extends StatelessWidget {
  const AppPeriodSelector({
    super.key,
    required this.label,
    required this.selected,
    required this.options,
    required this.onSelected,
    this.onHero = false,
  });

  final String label;
  final T selected;
  final List<AppPeriodOption<T>> options;
  final ValueChanged<T> onSelected;
  final bool onHero;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final foreground = onHero ? colors.onPrimary : colors.textSecondary;
    final background = onHero
        ? colors.onPrimary.withValues(alpha: 0.16)
        : colors.surface;
    final border = onHero
        ? colors.onPrimary.withValues(alpha: 0.18)
        : colors.border;

    return PopupMenuButton<T>(
      tooltip: AppLocalizations.of(context).periodSelectTooltip,
      initialValue: selected,
      onSelected: onSelected,
      color: colors.surface,
      elevation: 8,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.mediumBorder),
      itemBuilder: (context) => options
          .map(
            (option) => PopupMenuItem<T>(
              value: option.value,
              child: Text(
                option.label,
                style: AppTypography.body.copyWith(
                  color: option.value == selected
                      ? colors.primaryDeep
                      : colors.textPrimary,
                  fontWeight: option.value == selected
                      ? FontWeight.w600
                      : FontWeight.w400,
                ),
              ),
            ),
          )
          .toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 7,
        ),
        decoration: BoxDecoration(
          color: background,
          borderRadius: AppRadii.fullBorder,
          border: Border.all(color: border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: AppTypography.label.copyWith(
                color: foreground,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 16,
              color: foreground,
            ),
          ],
        ),
      ),
    );
  }
}
