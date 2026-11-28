import 'package:finance_app/design_system/design_system.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget buildNavigationApp({
  required String locale,
  required ValueChanged<int> onDestinationSelected,
  required VoidCallback onAddPressed,
}) {
  return MaterialApp(
    locale: Locale(locale),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    theme: AppTheme.light,
    home: Scaffold(
      bottomNavigationBar: AppBottomNavigation(
        selectedIndex: 0,
        onDestinationSelected: onDestinationSelected,
        onAddPressed: onAddPressed,
      ),
    ),
  );
}

void main() {
  for (final entry in {
    'ru': ['Главная', 'Отчет', 'План', 'Настройки'],
    'en': ['Home', 'Report', 'Plan', 'Settings'],
  }.entries) {
    testWidgets('нижняя навигация локализуется: ${entry.key}', (tester) async {
      int? selected;
      var addPressed = 0;

      await tester.pumpWidget(
        buildNavigationApp(
          locale: entry.key,
          onDestinationSelected: (index) => selected = index,
          onAddPressed: () => addPressed++,
        ),
      );

      for (final label in entry.value) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.text('Accounts'), findsNothing);

      for (var index = 0; index < entry.value.length; index++) {
        await tester.tap(find.text(entry.value[index]));
        expect(selected, index);
      }

      await tester.tap(find.byKey(const Key('add-transaction-button')));
      expect(addPressed, 1);
    });
  }
}
