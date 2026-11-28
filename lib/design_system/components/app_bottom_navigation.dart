import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_shadows.dart';
import '../tokens/app_typography.dart';
import 'floating_add_button.dart';

class AppNavigationDestination {
  const AppNavigationDestination({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// Общая нижняя навигация: 4 раздела и отдельная кнопка добавления.
class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.onAddPressed,
    this.destinations,
  });

  /// -1 означает, что ни один раздел не активен (подэкран).
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final VoidCallback onAddPressed;
  final List<AppNavigationDestination>? destinations;

  static List<AppNavigationDestination> defaultDestinations(
    AppLocalizations l10n,
  ) => [
    AppNavigationDestination(icon: Icons.home_rounded, label: l10n.navHome),
    AppNavigationDestination(
      icon: Icons.bar_chart_rounded,
      label: l10n.navReport,
    ),
    AppNavigationDestination(icon: Icons.flag_rounded, label: l10n.navPlan),
    AppNavigationDestination(
      icon: Icons.settings_rounded,
      label: l10n.navSettings,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final items =
        destinations ?? defaultDestinations(AppLocalizations.of(context));
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 8),
      child: SizedBox(
        height: 96,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            Positioned(
              left: 12,
              right: 12,
              bottom: 0,
              height: 76,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.navBackground,
                  borderRadius: BorderRadius.circular(AppRadii.large),
                  border: Border.all(
                    color: colors.isDark
                        ? colors.border.withValues(alpha: 0.7)
                        : Colors.transparent,
                  ),
                  boxShadow: AppShadows.navigation(colors),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Row(
                    children: [
                      _destination(context, 0, items),
                      _destination(context, 1, items),
                      const SizedBox(width: 64),
                      _destination(context, 2, items),
                      _destination(context, 3, items),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Center(
                child: FloatingAddButton(
                  key: const Key('add-transaction-button'),
                  onPressed: onAddPressed,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _destination(
    BuildContext context,
    int index,
    List<AppNavigationDestination> items,
  ) {
    final colors = context.appColors;
    final destination = items[index];
    final isSelected = selectedIndex == index;
    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        label: destination.label,
        child: InkWell(
          onTap: () => onDestinationSelected(index),
          borderRadius: BorderRadius.circular(AppRadii.medium),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                destination.icon,
                size: 21,
                color: isSelected ? colors.textPrimary : colors.navInactive,
              ),
              const SizedBox(height: 4),
              Text(
                destination.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.navLabel.copyWith(
                  color: isSelected ? colors.textPrimary : colors.navInactive,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
