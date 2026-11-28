enum ThemeModeSetting { system, light, dark }

extension ThemeModeSettingX on ThemeModeSetting {
  String get label => switch (this) {
    ThemeModeSetting.system => 'Системная',
    ThemeModeSetting.light => 'Светлая',
    ThemeModeSetting.dark => 'Темная',
  };
}

class AppSettings {
  final String defaultCurrency;
  final ThemeModeSetting themeMode;
  final String locale;
  final String? activeSpaceId;

  const AppSettings({
    required this.defaultCurrency,
    required this.themeMode,
    required this.locale,
    this.activeSpaceId,
  });

  AppSettings copyWith({
    String? defaultCurrency,
    ThemeModeSetting? themeMode,
    String? locale,
    String? activeSpaceId,
  }) {
    return AppSettings(
      defaultCurrency: defaultCurrency ?? this.defaultCurrency,
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
      activeSpaceId: activeSpaceId ?? this.activeSpaceId,
    );
  }
}
