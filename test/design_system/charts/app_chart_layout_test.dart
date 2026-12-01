import 'package:finance_app/design_system/design_system.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

ChartData _manyPoints() => ChartData(
  series: [
    ChartSeries(
      id: 'daily',
      label: 'Расходы',
      currencyCode: 'RUB',
      decimalDigits: 2,
      points: [
        for (var day = 1; day <= 31; day++)
          ChartPoint(
            label: '$day',
            minor: BigInt.from(120000 + (day % 5) * 30000),
          ),
      ],
    ),
  ],
);

ChartData _singleSeries() => ChartData(
  series: [
    ChartSeries(
      id: 'income',
      label: 'Доходы',
      currencyCode: 'RUB',
      decimalDigits: 2,
      points: [
        ChartPoint(label: 'Янв', minor: BigInt.from(100)),
        ChartPoint(label: 'Фев', minor: BigInt.from(250)),
        ChartPoint(label: 'Мар', minor: BigInt.from(175)),
      ],
    ),
  ],
);

ChartData _longLabels() => ChartData(
  series: [
    ChartSeries(
      id: 'categories',
      label: 'Категории',
      currencyCode: 'RUB',
      decimalDigits: 2,
      points: [
        ChartPoint(
          label: 'Очень длинное название категории расходов',
          minor: BigInt.from(100),
        ),
        ChartPoint(
          label: 'Ещё одно длинное название категории',
          minor: BigInt.from(200),
        ),
      ],
    ),
  ],
);

Widget _harness(
  Widget child, {
  double textScale = 1,
  Locale locale = const Locale('ru'),
}) {
  return MaterialApp(
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('320 dp × 31 точка: нет overflow и подписи прорежены', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _harness(
        AppChart(
          type: ChartType.bar,
          state: ChartState.data(_manyPoints()),
          height: 240,
          showLegend: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('17'), findsNothing);
  });

  testWidgets('textScaler 2.0 не вызывает overflow', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _harness(
        AppChart(
          type: ChartType.bar,
          state: ChartState.data(_manyPoints()),
          height: 240,
        ),
        textScale: 2,
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('высота графика берётся из параметра', (tester) async {
    await tester.pumpWidget(
      _harness(
        AppChart(
          key: const ValueKey('chart'),
          type: ChartType.line,
          state: ChartState.data(_singleSeries()),
          height: 240,
          showLegend: false,
        ),
      ),
    );

    expect(tester.getSize(find.byKey(const ValueKey('chart'))).height, 240);
  });

  testWidgets('длинные названия категорий обрезаются ellipsis', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _harness(
        AppChart(
          type: ChartType.bar,
          state: ChartState.data(_longLabels()),
          height: 240,
          showLegend: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            widget.overflow == TextOverflow.ellipsis &&
            widget.data == 'Очень длинное название категории расходов',
      ),
      findsWidgets,
    );
  });

  testWidgets('смена темы и языка на открытом графике не бросает', (
    tester,
  ) async {
    await tester.pumpWidget(const _SwitchableHarness());
    await tester.pumpAndSettle();

    await tester.tapAt(tester.getCenter(find.byType(LineChart)));
    await tester.pump();
    expect(find.text('Фев: 2,50 RUB'), findsOneWidget);

    await tester.tap(find.text('theme'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Фев: 2,50 RUB'), findsOneWidget);

    await tester.tap(find.text('lang'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Фев: 2.50 RUB'), findsOneWidget);
  });
}

class _SwitchableHarness extends StatefulWidget {
  const _SwitchableHarness();

  @override
  State<_SwitchableHarness> createState() => _SwitchableHarnessState();
}

class _SwitchableHarnessState extends State<_SwitchableHarness> {
  ThemeMode _mode = ThemeMode.light;
  Locale _locale = const Locale('ru');

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _mode,
      locale: _locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: Scaffold(
        body: Column(
          children: [
            TextButton(
              onPressed: () => setState(() => _mode = ThemeMode.dark),
              child: const Text('theme'),
            ),
            TextButton(
              onPressed: () => setState(() => _locale = const Locale('en')),
              child: const Text('lang'),
            ),
            SizedBox(
              width: 400,
              child: AppChart(
                type: ChartType.line,
                state: ChartState.data(_singleSeries()),
                height: 240,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
