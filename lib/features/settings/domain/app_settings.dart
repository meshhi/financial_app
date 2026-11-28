import '../../../app/locale/app_language.dart';

enum ThemeModeSetting { system, light, dark }

class AppSettings {
  final String defaultCurrency;
  final ThemeModeSetting themeMode;
  final String locale;
  final String? activeSpaceId;

  /// Последнее состояние раскрытия секции Active Accounts на Home.
  final bool accountsExpanded;

  /// Сохраненный режим языка; допустимые значения — `system`, `ru`, `en`.
  AppLanguage get language => AppLanguageX.fromStorage(locale);

  const AppSettings({
    required this.defaultCurrency,
    required this.themeMode,
    required this.locale,
    this.activeSpaceId,
    this.accountsExpanded = false,
  });

  AppSettings copyWith({
    String? defaultCurrency,
    ThemeModeSetting? themeMode,
    String? locale,
    AppLanguage? language,
    String? activeSpaceId,
    bool? accountsExpanded,
  }) {
    return AppSettings(
      defaultCurrency: defaultCurrency ?? this.defaultCurrency,
      themeMode: themeMode ?? this.themeMode,
      locale: language?.storageValue ?? locale ?? this.locale,
      activeSpaceId: activeSpaceId ?? this.activeSpaceId,
      accountsExpanded: accountsExpanded ?? this.accountsExpanded,
    );
  }
}
