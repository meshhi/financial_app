import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Мягкие рассеянные тени. В Dark Theme тени темнее и менее заметны.
abstract final class AppShadows {
  static List<BoxShadow> card(AppThemeColors colors) {
    if (colors.isDark) {
      return const [
        BoxShadow(
          color: Color(0x33000000),
          blurRadius: 18,
          offset: Offset(0, 8),
        ),
      ];
    }
    return const [
      BoxShadow(color: Color(0x0F1B1530), blurRadius: 24, offset: Offset(0, 8)),
      BoxShadow(color: Color(0x08000000), blurRadius: 4, offset: Offset(0, 1)),
    ];
  }

  static List<BoxShadow> navigation(AppThemeColors colors) {
    if (colors.isDark) {
      return const [
        BoxShadow(
          color: Color(0x66000000),
          blurRadius: 28,
          offset: Offset(0, 10),
        ),
      ];
    }
    return const [
      BoxShadow(
        color: Color(0x1A2A1B4D),
        blurRadius: 30,
        offset: Offset(0, 10),
      ),
      BoxShadow(color: Color(0x0A000000), blurRadius: 6, offset: Offset(0, 2)),
    ];
  }

  static List<BoxShadow> purpleGlow(AppThemeColors colors) {
    return [
      BoxShadow(
        color: colors.primary.withValues(alpha: colors.isDark ? 0.35 : 0.45),
        blurRadius: 24,
        offset: const Offset(0, 10),
      ),
    ];
  }

  /// Тень нижней панели: направлена вверх, чтобы отделить шит от контента.
  static List<BoxShadow> sheet(AppThemeColors colors) {
    return [
      BoxShadow(
        color: Color(0xFF000000).withValues(alpha: colors.isDark ? 0.45 : 0.18),
        blurRadius: 32,
        offset: const Offset(0, -8),
      ),
    ];
  }

  /// Небольшая тень выбранного сегмента.
  static List<BoxShadow> segment(AppThemeColors colors) {
    return [
      BoxShadow(
        color: Color(0xFF000000).withValues(alpha: colors.isDark ? 0.24 : 0.06),
        blurRadius: 10,
        offset: const Offset(0, 3),
      ),
    ];
  }
}
