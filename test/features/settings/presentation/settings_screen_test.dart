import 'package:finance_app/app/di.dart';
import 'package:finance_app/app/locale/app_language.dart';
import 'package:finance_app/features/currencies/currencies.dart';
import 'package:finance_app/features/settings/domain/app_settings.dart';
import 'package:finance_app/features/settings/presentation/settings_screen.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/home_test_support.dart';

Widget buildSettingsApp(FakeSettingsRepository settings) {
  return ProviderScope(
    overrides: [
      settingsRepositoryProvider.overrideWithValue(settings),
      currenciesProvider.overrideWith((ref) => Stream.value([rub])),
    ],
    child: Consumer(
      builder: (context, ref, _) {
        final localeValue = ref.watch(settingsProvider).value?.locale;
        final locale = localeValue == null || localeValue == 'system'
            ? null
            : Locale(localeValue);
        return MaterialApp(
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: const SettingsScreen(),
        );
      },
    ),
  );
}

void main() {
  testWidgets('язык сохраняется сразу и применяется без перезапуска', (
    tester,
  ) async {
    final settings = FakeSettingsRepository();
    await tester.pumpWidget(buildSettingsApp(settings));
    await tester.pumpAndSettle();

    expect(find.text('Язык'), findsOneWidget);
    expect(find.text('Сохранить'), findsOneWidget);

    await tester.tap(find.byType(DropdownButtonFormField<AppLanguage>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English').last);
    await tester.pumpAndSettle();

    expect(settings.value.locale, 'en');
    expect(settings.saveCount, 1);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    // Незакоммиченные валюта и тема не перезаписываются сменой языка.
    expect(settings.value.defaultCurrency, 'RUB');
  });

  testWidgets('на узком экране нет overflow в обеих локалях', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(() => tester.view.resetPhysicalSize());

    for (final locale in ['ru', 'en']) {
      final settings = FakeSettingsRepository(
        initial: AppSettings(
          defaultCurrency: 'RUB',
          themeMode: ThemeModeSetting.light,
          locale: locale,
        ),
      );
      await tester.pumpWidget(buildSettingsApp(settings));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('доступен системный режим языка', (tester) async {
    final settings = FakeSettingsRepository();
    await tester.pumpWidget(buildSettingsApp(settings));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<AppLanguage>));
    await tester.pumpAndSettle();
    expect(find.text('Системный'), findsOneWidget);
    expect(find.text('Русский'), findsNWidgets(2));
    expect(find.text('English'), findsOneWidget);
  });
}
