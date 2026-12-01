import 'package:finance_app/design_system/charts/chart_style.dart';
import 'package:finance_app/design_system/design_system.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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

ChartData _twoCurrencies() => ChartData(
  series: [
    ChartSeries(
      id: 'rub',
      label: 'Доходы',
      currencyCode: 'RUB',
      decimalDigits: 2,
      points: [
        ChartPoint(label: 'Янв', minor: BigInt.from(100)),
        ChartPoint(label: 'Фев', minor: BigInt.from(200)),
        ChartPoint(label: 'Мар', minor: BigInt.from(300)),
      ],
    ),
    ChartSeries(
      id: 'usd',
      label: 'Расходы',
      currencyCode: 'USD',
      decimalDigits: 2,
      points: [
        ChartPoint(label: 'Янв', minor: BigInt.from(10)),
        ChartPoint(label: 'Фев', minor: BigInt.from(20)),
        ChartPoint(label: 'Мар', minor: BigInt.from(30)),
      ],
    ),
  ],
);

ChartData _donut() => ChartData(
  series: [
    ChartSeries(
      id: 'categories',
      label: 'Категории',
      currencyCode: 'RUB',
      decimalDigits: 2,
      points: [
        ChartPoint(label: 'Продукты', minor: BigInt.from(100)),
        ChartPoint(label: 'Транспорт', minor: BigInt.from(100)),
        ChartPoint(label: 'Жильё', minor: BigInt.from(100)),
        ChartPoint(label: 'Прочее', minor: BigInt.from(100)),
      ],
    ),
  ],
);

Widget _harness(Widget child) {
  return MaterialApp(
    theme: AppTheme.light,
    locale: const Locale('ru'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    home: Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 400, height: 600, child: child),
      ),
    ),
  );
}

void main() {
  testWidgets('нажатие показывает точную сумму с кодом валюты', (tester) async {
    await tester.pumpWidget(
      _harness(
        AppChart(
          type: ChartType.line,
          state: ChartState.data(_singleSeries()),
          height: 240,
        ),
      ),
    );

    await tester.tapAt(tester.getCenter(find.byType(LineChart)));
    await tester.pump();

    expect(find.text('Фев: 2,50 RUB'), findsOneWidget);
  });

  testWidgets(
    'горизонтальный drag меняет индекс, отпускание скрывает tooltip',
    (tester) async {
      await tester.pumpWidget(
        _harness(
          AppChart(
            type: ChartType.line,
            state: ChartState.data(_singleSeries()),
            height: 240,
          ),
        ),
      );

      final gesture = await tester.startGesture(const Offset(50, 120));
      await gesture.moveBy(const Offset(300, 0));
      await tester.pump();

      expect(find.text('Мар: 1,75 RUB'), findsOneWidget);

      await gesture.up();
      await tester.pump();

      expect(find.text('Мар: 1,75 RUB'), findsNothing);
    },
  );

  testWidgets('нажатие вне порога скрывает tooltip', (tester) async {
    await tester.pumpWidget(
      _harness(
        AppChart(
          type: ChartType.line,
          state: ChartState.data(_singleSeries()),
          height: 240,
        ),
      ),
    );

    await tester.tapAt(tester.getCenter(find.byType(LineChart)));
    await tester.pump();
    expect(find.text('Фев: 2,50 RUB'), findsOneWidget);

    await tester.tapAt(const Offset(5, 120));
    await tester.pump();
    expect(find.text('Фев: 2,50 RUB'), findsNothing);
  });

  testWidgets('вертикальный drag внутри ListView прокручивает список', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        ListView(
          children: [
            AppChart(
              type: ChartType.line,
              state: ChartState.data(_singleSeries()),
              height: 240,
              showLegend: false,
            ),
            const SizedBox(height: 800, child: Text('низ')),
          ],
        ),
      ),
    );

    final position = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position;
    expect(position.pixels, 0);

    final gesture = await tester.startGesture(const Offset(200, 200));
    for (var step = 0; step < 11; step++) {
      await gesture.moveBy(const Offset(0, -20));
      await tester.pump();
    }
    await gesture.up();
    await tester.pumpAndSettle();

    expect(position.pixels, greaterThan(0));
    expect(find.textContaining('RUB'), findsNothing);
  });

  testWidgets('две валюты не суммируются и видны в легенде и tooltip', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        AppChart(
          type: ChartType.line,
          state: ChartState.data(_twoCurrencies()),
          height: 240,
        ),
      ),
    );

    expect(find.text('Доходы · RUB'), findsOneWidget);
    expect(find.text('Расходы · USD'), findsOneWidget);

    await tester.tapAt(tester.getCenter(find.byType(LineChart)));
    await tester.pump();

    expect(find.text('Доходы · Фев: 2,00 RUB'), findsOneWidget);
    expect(find.text('Расходы · Фев: 0,20 USD'), findsOneWidget);
  });

  testWidgets('ось значений не выводит код валюты', (tester) async {
    await tester.pumpWidget(
      _harness(
        AppChart(
          type: ChartType.line,
          state: ChartState.data(_singleSeries()),
          height: 240,
          showLegend: false,
        ),
      ),
    );

    expect(find.textContaining('RUB'), findsNothing);
    expect(find.textContaining('USD'), findsNothing);
  });

  testWidgets('Donut выбирает сектор нажатием и сбрасывается в центре', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        AppChart(
          type: ChartType.donut,
          state: ChartState.data(_donut()),
          height: 240,
        ),
      ),
    );

    final pie = find.byType(PieChart);
    final geometry = ChartDonutGeometry.resolve(tester.getSize(pie));
    final origin = tester.getTopLeft(pie);
    final radius = (geometry.innerRadius + geometry.outerRadius) / 2;

    // Первый сектор начинается сверху и идёт по часовой стрелке.
    await tester.tapAt(origin + geometry.center + Offset(0, -radius));
    await tester.pump();
    expect(find.text('Категории · Продукты: 1,00 RUB'), findsOneWidget);

    await tester.tapAt(origin + geometry.center);
    await tester.pump();
    expect(find.text('Категории · Продукты: 1,00 RUB'), findsNothing);
  });

  testWidgets('Bar выбирает категорию нажатием по её центру', (tester) async {
    await tester.pumpWidget(
      _harness(
        AppChart(
          type: ChartType.bar,
          state: ChartState.data(_singleSeries()),
          height: 240,
        ),
      ),
    );

    await tester.tapAt(tester.getCenter(find.byType(BarChart)));
    await tester.pump();

    expect(find.text('Фев: 2,50 RUB'), findsOneWidget);
  });
}
