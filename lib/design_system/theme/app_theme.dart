import 'package:material_ui/material_ui.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_typography.dart';

/// Единые Light и Dark темы приложения.
///
/// Material 3 используется как техническая основа, но визуальные значения
/// берутся из собственных токенов.
abstract final class AppTheme {
  static final ThemeData light = _build(AppThemeColors.light);
  static final ThemeData dark = _build(AppThemeColors.dark);

  static ThemeData _build(AppThemeColors colors) {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: colors.primary,
          brightness: colors.brightness,
        ).copyWith(
          primary: colors.primary,
          onPrimary: colors.onPrimary,
          primaryContainer: colors.primarySoft,
          onPrimaryContainer: colors.textPrimary,
          secondary: colors.orange,
          onSecondary: colors.onPrimary,
          secondaryContainer: colors.orangeSoft,
          onSecondaryContainer: colors.textPrimary,
          tertiary: colors.blue,
          error: colors.expense,
          onError: colors.onPrimary,
          surface: colors.surface,
          onSurface: colors.textPrimary,
          surfaceContainerLowest: colors.background,
          surfaceContainerLow: colors.panel,
          surfaceContainer: colors.surfaceMuted,
          surfaceContainerHigh: colors.surface,
          surfaceContainerHighest: colors.surfaceElevated,
          onSurfaceVariant: colors.textSecondary,
          outline: colors.border,
          outlineVariant: colors.divider,
          shadow: const Color(0xFF000000),
          scrim: colors.scrim,
        );

    final textTheme = AppTypography.textTheme(
      colors.textPrimary,
      colors.textSecondary,
    );

    final inputBorder = OutlineInputBorder(
      borderRadius: AppRadii.smallBorder,
      borderSide: BorderSide(color: colors.border),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: colors.brightness,
      fontFamily: AppTypography.fontFamily,
      colorScheme: scheme,
      extensions: [colors],
      scaffoldBackgroundColor: colors.background,
      canvasColor: colors.background,
      dividerColor: colors.divider,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      iconTheme: IconThemeData(color: colors.textPrimary, size: 22),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        foregroundColor: colors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppTypography.sectionTitle.copyWith(
          color: colors.textPrimary,
          fontSize: 18,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colors.divider,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        hintStyle: AppTypography.body.copyWith(color: colors.textTertiary),
        labelStyle: AppTypography.body.copyWith(color: colors.textSecondary),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: colors.primary, width: 1.4),
        ),
        errorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: colors.expense),
        ),
        focusedErrorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: colors.expense, width: 1.4),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          disabledBackgroundColor: colors.surfaceMuted,
          disabledForegroundColor: colors.textTertiary,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadii.mediumBorder,
          ),
          textStyle: AppTypography.label.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.textPrimary,
          minimumSize: const Size(48, 48),
          side: BorderSide(color: colors.border),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadii.mediumBorder,
          ),
          textStyle: AppTypography.label.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.primaryDeep,
          minimumSize: const Size(44, 44),
          textStyle: AppTypography.label.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: colors.surface,
        modalBarrierColor: colors.scrim,
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.sheetBorder),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.textPrimary,
        contentTextStyle: AppTypography.body.copyWith(color: colors.background),
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadii.mediumBorder,
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadii.mediumBorder,
        ),
        textStyle: AppTypography.body.copyWith(color: colors.textPrimary),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.largeBorder),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surfaceMuted,
        selectedColor: colors.primarySoft,
        labelStyle: AppTypography.label.copyWith(color: colors.textPrimary),
        side: BorderSide.none,
        shape: const StadiumBorder(),
      ),
      splashFactory: InkRipple.splashFactory,
      visualDensity: VisualDensity.standard,
    );
  }
}
