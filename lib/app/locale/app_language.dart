import 'package:finance_app/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';

/// Режим выбора языка: системный или принудительно заданный пользователем.
enum AppLanguage { system, ru, en }

extension AppLanguageX on AppLanguage {
  /// Значение, сохраняемое в существующем ключе `locale` таблицы `settings`.
  String get storageValue => name;

  /// Для системного режима `MaterialApp` должен получить `null`.
  Locale? get flutterLocale => switch (this) {
    AppLanguage.system => null,
    AppLanguage.ru => const Locale('ru'),
    AppLanguage.en => const Locale('en'),
  };

  static AppLanguage fromStorage(String? value) =>
      AppLanguage.values.asNameMap()[value] ?? AppLanguage.system;

  String label(AppLocalizations l10n) => switch (this) {
    AppLanguage.system => l10n.languageSystem,
    AppLanguage.ru => l10n.languageRussian,
    AppLanguage.en => l10n.languageEnglish,
  };
}
