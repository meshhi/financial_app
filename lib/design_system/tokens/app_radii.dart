import 'package:material_ui/material_ui.dart';

abstract final class AppRadii {
  static const small = 12.0;
  static const medium = 16.0;
  static const large = 20.0;
  static const extraLarge = 30.0;
  static const sheet = extraLarge;
  static const full = 999.0;

  static const smallBorder = BorderRadius.all(Radius.circular(small));
  static const mediumBorder = BorderRadius.all(Radius.circular(medium));
  static const largeBorder = BorderRadius.all(Radius.circular(large));
  static const extraLargeBorder = BorderRadius.all(Radius.circular(extraLarge));
  static const sheetBorder = BorderRadius.vertical(top: Radius.circular(sheet));
  static const fullBorder = BorderRadius.all(Radius.circular(full));
}
