import 'package:finance_app/app/locale/app_language.dart';
import 'package:finance_app/features/settings/domain/app_settings.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('неизвестное значение locale трактуется как системный режим', () {
    expect(AppLanguageX.fromStorage(null), AppLanguage.system);
    expect(AppLanguageX.fromStorage('fr'), AppLanguage.system);
    expect(AppLanguageX.fromStorage('ru'), AppLanguage.ru);
    expect(AppLanguageX.fromStorage('en'), AppLanguage.en);
  });

  test('системный режим не задает принудительную локаль', () {
    expect(AppLanguage.system.flutterLocale, isNull);
    expect(AppLanguage.ru.flutterLocale, const Locale('ru'));
    expect(AppLanguage.en.flutterLocale, const Locale('en'));
  });

  test('copyWith сохраняет режим языка как строку настроек', () {
    const settings = AppSettings(
      defaultCurrency: 'RUB',
      themeMode: ThemeModeSetting.light,
      locale: 'system',
    );
    expect(settings.copyWith(language: AppLanguage.en).locale, 'en');
    expect(settings.language, AppLanguage.system);
  });
}
