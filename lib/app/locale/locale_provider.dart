import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../di.dart';
import 'app_language.dart';

/// Режим языка, выбранный пользователем.
final selectedLanguageProvider = Provider<AppLanguage>((ref) {
  return AppLanguageX.fromStorage(ref.watch(settingsProvider).value?.locale);
});

/// `Locale` для корневого `MaterialApp`.
///
/// Системный режим возвращает `null`, чтобы Flutter сам определил локаль
/// устройства; принудительные `ru`/`en` передаются явно.
final activeLocaleProvider = Provider<Locale?>((ref) {
  return ref.watch(selectedLanguageProvider).flutterLocale;
});

/// Фактическая локаль приложения, включая системный режим.
///
/// Используется там, где нет `BuildContext` (форматтеры, подписи провайдеров).
final effectiveLocaleProvider = Provider<Locale>((ref) {
  final selected = ref.watch(selectedLanguageProvider);
  if (selected != AppLanguage.system) {
    return selected.flutterLocale!;
  }
  final system = WidgetsBinding.instance.platformDispatcher.locale;
  final supported = AppLocalizations.supportedLocales.any(
    (locale) => locale.languageCode == system.languageCode,
  );
  return supported ? Locale(system.languageCode) : const Locale('en');
});

/// Локализованные строки для слоев вне виджетов.
///
/// Delegate сгенерированного класса асинхронно загружает сообщения выбранной
/// локали; в UI вместо этого используется `AppLocalizations.of(context)`.
final appLocalizationsProvider = FutureProvider<AppLocalizations>((ref) {
  return AppLocalizations.delegate.load(ref.watch(effectiveLocaleProvider));
});
