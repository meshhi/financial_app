import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../tokens/app_colors.dart';
import 'app_buttons.dart';

/// Центральная кнопка добавления операции.
class FloatingAddButton extends StatelessWidget {
  const FloatingAddButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.45),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: AppGradientCircleButton(
        icon: Icons.add_rounded,
        onPressed: onPressed,
        size: 52,
        iconSize: 26,
        semanticLabel: AppLocalizations.of(context).commonAddTransaction,
      ),
    );
  }
}
