import 'package:finance_app/design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _ThemeHarness extends StatefulWidget {
  const _ThemeHarness();

  @override
  State<_ThemeHarness> createState() => _ThemeHarnessState();
}

class _ThemeHarnessState extends State<_ThemeHarness> {
  ThemeMode _mode = ThemeMode.light;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _mode,
      home: Scaffold(
        body: Builder(
          builder: (context) => Column(
            children: [
              Text(Theme.of(context).brightness.name),
              TextButton(
                onPressed: () => setState(() => _mode = ThemeMode.dark),
                child: const Text('switch'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void main() {
  testWidgets('Light и Dark темы используют собственные поверхности', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: SizedBox()),
      ),
    );
    final lightContext = tester.element(find.byType(Scaffold));
    expect(Theme.of(lightContext).brightness, Brightness.light);
    expect(lightContext.appColors.background, AppPalette.lightBackground);
    expect(lightContext.appColors.panel, AppPalette.lightPanel);
    expect(Theme.of(lightContext).textTheme.bodyMedium?.fontFamily, 'Inter');
    expect(AppTypography.balance.fontSize, 34);
    expect(AppTypography.balance.fontWeight, FontWeight.w600);

    // Сохраняем значение до повторной сборки: Element переиспользуется,
    // поэтому после смены темы lightContext уже отражает Dark Theme.
    final lightPanel = lightContext.appColors.panel;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.dark,
        home: const Scaffold(body: SizedBox()),
      ),
    );
    await tester.pumpAndSettle();
    final darkContext = tester.element(find.byType(Scaffold));
    expect(Theme.of(darkContext).brightness, Brightness.dark);
    expect(darkContext.appColors.background, AppPalette.darkBackground);
    expect(darkContext.appColors.panel, AppPalette.darkSurface);
    expect(darkContext.appColors.panel, isNot(lightPanel));
    expect(Theme.of(darkContext).textTheme.bodyMedium?.fontFamily, 'Inter');
  });

  testWidgets('переключение ThemeMode меняет активную тему', (tester) async {
    await tester.pumpWidget(const _ThemeHarness());
    expect(find.text('light'), findsOneWidget);

    await tester.tap(find.text('switch'));
    await tester.pumpAndSettle();

    expect(find.text('dark'), findsOneWidget);
  });
}
