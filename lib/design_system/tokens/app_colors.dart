import 'package:material_ui/material_ui.dart';

/// Базовые брендовые цвета. Не использовать напрямую в экранах:
/// для семантики есть [AppThemeColors] и `context.appColors`.
abstract final class AppPalette {
  static const primary = Color(0xFFA276F2);
  static const primaryLight = Color(0xFFC09AFB);
  static const primaryDeep = Color(0xFF7B4FD6);
  static const orange = Color(0xFFFF794F);
  static const blue = Color(0xFF2FA5F4);
  static const income = Color(0xFF28C47A);
  static const expense = Color(0xFFF0445C);

  static const lightBackground = Color(0xFFF7F7FA);
  static const lightPanel = Color(0xFFFAFAFA);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightTextPrimary = Color(0xFF191919);
  static const lightTextSecondary = Color(0xFF6E6E78);
  static const lightDivider = Color(0xFFEEEEEE);

  static const darkBackground = Color(0xFF17141F);
  static const darkSurface = Color(0xFF25202F);
  static const darkSecondarySurface = Color(0xFF302442);
  static const darkTextPrimary = Color(0xFFF7F4FC);
  static const darkTextSecondary = Color(0xFFB8AEC7);
}

/// Семантические цвета темы.
///
/// Компоненты читают цвета только отсюда, чтобы Light и Dark Theme
/// оставались независимыми и не были простой инверсией друг друга.
@immutable
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  const AppThemeColors({
    required this.brightness,
    required this.primary,
    required this.primaryLight,
    required this.primaryDeep,
    required this.primarySoft,
    required this.orange,
    required this.orangeSoft,
    required this.blue,
    required this.blueSoft,
    required this.income,
    required this.incomeText,
    required this.incomeSoft,
    required this.expense,
    required this.expenseText,
    required this.expenseSoft,
    required this.background,
    required this.panel,
    required this.surface,
    required this.surfaceMuted,
    required this.surfaceElevated,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.divider,
    required this.border,
    required this.onPrimary,
    required this.heroStart,
    required this.heroMiddle,
    required this.heroEnd,
    required this.navBackground,
    required this.navInactive,
    required this.blackSurface,
    required this.scrim,
  });

  final Brightness brightness;
  final Color primary;
  final Color primaryLight;
  final Color primaryDeep;
  final Color primarySoft;
  final Color orange;
  final Color orangeSoft;
  final Color blue;
  final Color blueSoft;
  final Color income;
  final Color incomeText;
  final Color incomeSoft;
  final Color expense;
  final Color expenseText;
  final Color expenseSoft;
  final Color background;
  final Color panel;
  final Color surface;
  final Color surfaceMuted;
  final Color surfaceElevated;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color divider;
  final Color border;
  final Color onPrimary;
  final Color heroStart;
  final Color heroMiddle;
  final Color heroEnd;
  final Color navBackground;
  final Color navInactive;
  final Color blackSurface;
  final Color scrim;

  bool get isDark => brightness == Brightness.dark;

  static const light = AppThemeColors(
    brightness: Brightness.light,
    primary: AppPalette.primary,
    primaryLight: AppPalette.primaryLight,
    primaryDeep: AppPalette.primaryDeep,
    primarySoft: Color(0xFFEFE7FD),
    orange: AppPalette.orange,
    orangeSoft: Color(0xFFFFE9E1),
    blue: AppPalette.blue,
    blueSoft: Color(0xFFE3F3FE),
    income: AppPalette.income,
    incomeText: Color(0xFF1B9A5D),
    incomeSoft: Color(0xFFE2F8EE),
    expense: AppPalette.expense,
    expenseText: Color(0xFFD92E47),
    expenseSoft: Color(0xFFFDE7EA),
    background: AppPalette.lightBackground,
    panel: AppPalette.lightPanel,
    surface: AppPalette.lightSurface,
    surfaceMuted: Color(0xFFF3F1F8),
    surfaceElevated: AppPalette.lightSurface,
    textPrimary: AppPalette.lightTextPrimary,
    textSecondary: AppPalette.lightTextSecondary,
    textTertiary: Color(0xFF8C8C96),
    divider: AppPalette.lightDivider,
    border: AppPalette.lightDivider,
    onPrimary: Color(0xFFFFFFFF),
    heroStart: Color(0xFFC09AFB),
    heroMiddle: Color(0xFFA276F2),
    heroEnd: Color(0xFF7B4FD6),
    navBackground: AppPalette.lightSurface,
    navInactive: Color(0xFF8C8C96),
    blackSurface: Color(0xFF111111),
    scrim: Color(0x73000000),
  );

  static const dark = AppThemeColors(
    brightness: Brightness.dark,
    primary: AppPalette.primary,
    primaryLight: AppPalette.primaryLight,
    primaryDeep: AppPalette.primaryDeep,
    primarySoft: Color(0xFF3A2E52),
    orange: Color(0xFFFF8A65),
    orangeSoft: Color(0xFF3D2A28),
    blue: Color(0xFF5BB8F7),
    blueSoft: Color(0xFF1E3448),
    income: Color(0xFF4ADE9B),
    incomeText: Color(0xFF6FE7B3),
    incomeSoft: Color(0xFF1E3A30),
    expense: Color(0xFFFF6B7F),
    expenseText: Color(0xFFFF8A99),
    expenseSoft: Color(0xFF43242C),
    background: AppPalette.darkBackground,
    panel: AppPalette.darkSurface,
    surface: AppPalette.darkSecondarySurface,
    surfaceMuted: Color(0xFF2A2438),
    surfaceElevated: Color(0xFF3A2C50),
    textPrimary: AppPalette.darkTextPrimary,
    textSecondary: AppPalette.darkTextSecondary,
    textTertiary: Color(0xFF8F85A3),
    divider: Color(0xFF3A3347),
    border: Color(0xFF3A3347),
    onPrimary: Color(0xFFFFFFFF),
    heroStart: Color(0xFF7B5BC9),
    heroMiddle: Color(0xFF5B3FA8),
    heroEnd: Color(0xFF2E2350),
    navBackground: AppPalette.darkSurface,
    navInactive: Color(0xFF8F85A3),
    blackSurface: Color(0xFF0F0D14),
    scrim: Color(0x99000000),
  );

  @override
  AppThemeColors copyWith({
    Brightness? brightness,
    Color? primary,
    Color? primaryLight,
    Color? primaryDeep,
    Color? primarySoft,
    Color? orange,
    Color? orangeSoft,
    Color? blue,
    Color? blueSoft,
    Color? income,
    Color? incomeText,
    Color? incomeSoft,
    Color? expense,
    Color? expenseText,
    Color? expenseSoft,
    Color? background,
    Color? panel,
    Color? surface,
    Color? surfaceMuted,
    Color? surfaceElevated,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? divider,
    Color? border,
    Color? onPrimary,
    Color? heroStart,
    Color? heroMiddle,
    Color? heroEnd,
    Color? navBackground,
    Color? navInactive,
    Color? blackSurface,
    Color? scrim,
  }) {
    return AppThemeColors(
      brightness: brightness ?? this.brightness,
      primary: primary ?? this.primary,
      primaryLight: primaryLight ?? this.primaryLight,
      primaryDeep: primaryDeep ?? this.primaryDeep,
      primarySoft: primarySoft ?? this.primarySoft,
      orange: orange ?? this.orange,
      orangeSoft: orangeSoft ?? this.orangeSoft,
      blue: blue ?? this.blue,
      blueSoft: blueSoft ?? this.blueSoft,
      income: income ?? this.income,
      incomeText: incomeText ?? this.incomeText,
      incomeSoft: incomeSoft ?? this.incomeSoft,
      expense: expense ?? this.expense,
      expenseText: expenseText ?? this.expenseText,
      expenseSoft: expenseSoft ?? this.expenseSoft,
      background: background ?? this.background,
      panel: panel ?? this.panel,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      divider: divider ?? this.divider,
      border: border ?? this.border,
      onPrimary: onPrimary ?? this.onPrimary,
      heroStart: heroStart ?? this.heroStart,
      heroMiddle: heroMiddle ?? this.heroMiddle,
      heroEnd: heroEnd ?? this.heroEnd,
      navBackground: navBackground ?? this.navBackground,
      navInactive: navInactive ?? this.navInactive,
      blackSurface: blackSurface ?? this.blackSurface,
      scrim: scrim ?? this.scrim,
    );
  }

  @override
  AppThemeColors lerp(AppThemeColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t) ?? a;
    return AppThemeColors(
      brightness: t < 0.5 ? brightness : other.brightness,
      primary: mix(primary, other.primary),
      primaryLight: mix(primaryLight, other.primaryLight),
      primaryDeep: mix(primaryDeep, other.primaryDeep),
      primarySoft: mix(primarySoft, other.primarySoft),
      orange: mix(orange, other.orange),
      orangeSoft: mix(orangeSoft, other.orangeSoft),
      blue: mix(blue, other.blue),
      blueSoft: mix(blueSoft, other.blueSoft),
      income: mix(income, other.income),
      incomeText: mix(incomeText, other.incomeText),
      incomeSoft: mix(incomeSoft, other.incomeSoft),
      expense: mix(expense, other.expense),
      expenseText: mix(expenseText, other.expenseText),
      expenseSoft: mix(expenseSoft, other.expenseSoft),
      background: mix(background, other.background),
      panel: mix(panel, other.panel),
      surface: mix(surface, other.surface),
      surfaceMuted: mix(surfaceMuted, other.surfaceMuted),
      surfaceElevated: mix(surfaceElevated, other.surfaceElevated),
      textPrimary: mix(textPrimary, other.textPrimary),
      textSecondary: mix(textSecondary, other.textSecondary),
      textTertiary: mix(textTertiary, other.textTertiary),
      divider: mix(divider, other.divider),
      border: mix(border, other.border),
      onPrimary: mix(onPrimary, other.onPrimary),
      heroStart: mix(heroStart, other.heroStart),
      heroMiddle: mix(heroMiddle, other.heroMiddle),
      heroEnd: mix(heroEnd, other.heroEnd),
      navBackground: mix(navBackground, other.navBackground),
      navInactive: mix(navInactive, other.navInactive),
      blackSurface: mix(blackSurface, other.blackSurface),
      scrim: mix(scrim, other.scrim),
    );
  }
}

extension AppColorsContext on BuildContext {
  AppThemeColors get appColors =>
      Theme.of(this).extension<AppThemeColors>() ?? AppThemeColors.light;
}
