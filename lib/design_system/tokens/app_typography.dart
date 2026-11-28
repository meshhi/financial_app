import 'package:material_ui/material_ui.dart';

/// Типографическая шкала. Шрифт — Inter, цифры — tabular figures.
abstract final class AppTypography {
  static const fontFamily = 'Inter';

  static const _tabular = <FontFeature>[FontFeature.tabularFigures()];

  static const balance = TextStyle(
    fontFamily: fontFamily,
    fontSize: 34,
    fontWeight: FontWeight.w600,
    height: 1.12,
    letterSpacing: -0.7,
    fontFeatures: _tabular,
  );

  static const sectionTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 19,
    fontWeight: FontWeight.w600,
    height: 1.25,
    letterSpacing: -0.2,
  );

  static const cardTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );

  static const body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );

  static const caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.35,
  );

  static const label = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.3,
  );

  static const amountLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: -0.2,
    fontFeatures: _tabular,
  );

  static const amount = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.2,
    fontFeatures: _tabular,
  );

  static const navLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    height: 1.2,
  );

  static const overline = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0.6,
  );

  static TextTheme textTheme(Color primaryText, Color secondaryText) {
    return TextTheme(
      displayLarge: balance.copyWith(color: primaryText),
      displayMedium: balance.copyWith(color: primaryText, fontSize: 30),
      displaySmall: sectionTitle.copyWith(color: primaryText, fontSize: 26),
      headlineLarge: sectionTitle.copyWith(color: primaryText, fontSize: 24),
      headlineMedium: sectionTitle.copyWith(color: primaryText, fontSize: 22),
      headlineSmall: sectionTitle.copyWith(color: primaryText),
      titleLarge: sectionTitle.copyWith(color: primaryText),
      titleMedium: cardTitle.copyWith(color: primaryText, fontSize: 16),
      titleSmall: cardTitle.copyWith(color: primaryText),
      bodyLarge: body.copyWith(color: primaryText, fontSize: 16),
      bodyMedium: body.copyWith(color: primaryText),
      bodySmall: caption.copyWith(color: secondaryText),
      labelLarge: label.copyWith(
        color: primaryText,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: label.copyWith(color: secondaryText),
      labelSmall: caption.copyWith(
        color: secondaryText,
        fontSize: 11,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
